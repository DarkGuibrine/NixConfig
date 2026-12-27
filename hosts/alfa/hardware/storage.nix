{ config, inputs, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.alfa =
    { pkgs, ... }:
    {
      imports = [ inputs.disko-zfs.nixosModules.default ];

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

      # Só o dataset raiz do pool é gerenciado; os filhos herdam as propriedades
      # e datasets dinâmicos (Docker) ficam fora para não gerar planos de destroy.
      disko.zfs = {
        enable = true;
        settings = {
          ignoredDatasets = [ "zpool/*" ];
          ignoredProperties = [ "nixos:*" ];
          datasets."zpool".properties = {
            mountpoint = "none";
            compression = "zstd";
            atime = "off";
            xattr = "sa";
            dnodesize = "auto";
            acltype = "posix";
          };
        };
      };

      zramSwap = {
        enable = true;
        memoryPercent = 40;
        algorithm = "zstd";
      };
    };
}
