{
  hosts.Alfa.nixos =
    {
      config,
      inventory,
      pkgs,
      ...
    }:
    {
      # Ferramenta interativa estilo Time Machine para explorar e restaurar snapshots ZFS do Sanoid
      environment.systemPackages = [ pkgs.httm ];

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
        smartd.enable = true;

        zfs = {
          autoScrub.enable = true;
          trim.enable = true;
          zed.settings = {
            ZED_NOTIFY_VERBOSE = true;
            ZED_NTFY_TOPIC = "infra-alerts";
            ZED_NTFY_URL = "http://${inventory.netbirdIps.omega}:2586";
          };
        };

        sanoid = {
          enable = true;
          # Retenção semanal: 4 snapshots (~28 dias). O sanoid toma um snapshot por
          # semana na segunda 23:30 (weekly_wday/weekly_hour do sanoid.defaults.conf).
          # `weekly` não é opção tipada no módulo NixOS, mas o submodule é freeform e
          # repassa a chave para o sanoid.conf.
          # hourly/daily/monthly = 0: o autoprune descarta qualquer snapshot desses
          # tipos (inclusive os legados já criados antes desta mudança), deixando só
          # a janela semanal de ~1 mês.
          templates.default = {
            weekly = 4;
            hourly = 0;
            daily = 0;
            monthly = 0;
            autoprune = true;
            autosnap = true;
          };
          datasets = {
            "zpool/home" = {
              useTemplate = [ "default" ];
              recursive = true;
            };
            # Protege /var/lib/sbctl (chaves Secure Boot do Lanzaboote), /var/lib/open-webui, VMs e bancos locais
            "zpool/var" = {
              useTemplate = [ "default" ];
              recursive = true;
            };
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
