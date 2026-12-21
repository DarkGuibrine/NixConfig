{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.alfa =
    { config, pkgs, ... }:
    {
      # Builds grandes não cabem no /tmp em tmpfs; o daemon usa /var/tmp (ZFS).
      systemd.services.nix-daemon.environment.TMPDIR = "/var/tmp";

      boot = {
        # Mantém /tmp em RAM (com spillover em ZRAM), poupando escritas CoW efêmeras em zpool/root
        tmp = {
          useTmpfs = true;
          tmpfsSize = "50%";
        };

        zfs = {
          package = pkgs.zfs_cachyos;
          forceImportRoot = false;
        };

        # Limita o ZFS ARC entre 1 GiB e 12 GiB: por padrão o OpenZFS pode crescer
        # até ~30 GiB nos 32 GB de RAM, reduzindo MemAvailable e competindo com
        # jogos pesados, VMs (winboat) e llama.cpp com systemd-oomd ativo.
        extraModprobeConfig = ''
          options zfs zfs_arc_min=1073741824 zfs_arc_max=12884901888
        '';
      };

      services = {
        smartd = {
          enable = true;
          notifications.mail = {
            enable = true;
            recipient = "root";
            sender = "smartd@Alfa";
            mailer = pkgs.writeShellScript "smartd-ntfy-mailer" ''
              set -eu
              message="$(cat)"
              ${pkgs.curl}/bin/curl -fsS -m 10 \
                -H "Title: SMART alerta (Alfa)" \
                --data-binary "$message" \
                "http://${inventory.netbirdIps.omega}:2586/infra-alerts" \
                >/dev/null 2>&1 || true
            '';
          };
        };

        zfs = {
          autoScrub.enable = true;
          trim.enable = true;
          zed.settings = {
            ZED_NOTIFY_VERBOSE = true;
            ZED_NTFY_TOPIC = "infra-alerts";
            ZED_NTFY_URL = "http://${inventory.netbirdIps.omega}:2586";
          };
        };
      };

      # Aplica propriedades recomendadas pela Wiki do NixOS de forma idempotente (sem formatar)
      systemd.services.zfs-dataset-tuning = {
        description = "Ensure recommended ZFS dataset properties on zpool";
        wantedBy = [ "multi-user.target" ];
        after = [ "zfs-import.target" ];
        path = [ config.boot.zfs.package ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = pkgs.writeShellScript "zfs-dataset-tuning" ''
            set -euo pipefail
            if ! zpool list -H -o name zpool >/dev/null 2>&1; then
              exit 0
            fi

            ensure_prop() {
              local ds="$1"
              local prop="$2"
              local target="$3"
              local current
              if ! zfs list -H -o name "$ds" >/dev/null 2>&1; then
                return 0
              fi
              current=$(zfs get -H -o value "$prop" "$ds")
              if [ "$current" != "$target" ]; then
                echo "Ajustando $ds $prop: $current -> $target"
                zfs set "$prop=$target" "$ds"
              fi
            }

            ensure_prop zpool compression zstd
            ensure_prop zpool atime off
            ensure_prop zpool xattr sa
            ensure_prop zpool dnodesize auto
            ensure_prop zpool acltype posixacl

            # Ajusta `recordsize` por carga caso os datasets filhos dedicados existam (sem montar sobre diretórios cheios)
            ensure_prop zpool/var/lib/postgresql recordsize 16K
            ensure_prop zpool/var/lib/llama-cpp recordsize 1M
          '';
        };
      };

      zramSwap = {
        enable = true;
        memoryPercent = 40;
        algorithm = "zstd";
      };
    };
}
