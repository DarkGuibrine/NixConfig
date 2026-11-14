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

        sanoid = {
          enable = true;
          templates.default = {
            hourly = 24;
            daily = 7;
            monthly = 1;
            autoprune = true;
            autosnap = true;
          };
          datasets."zpool/home" = {
            useTemplate = [ "default" ];
            recursive = true;
          };
        };

        # Replicação incremental ZFS (habilite e ajuste o target quando conectar disco/servidor de backup)
        # syncoid = {
        #   enable = true;
        #   interval = "daily";
        #   commands."zpool/home" = {
        #     target = "backup-pool/alfa-home";
        #     recursive = true;
        #   };
        # };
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
              local prop="$1"
              local target="$2"
              local current
              current=$(zfs get -H -o value "$prop" zpool)
              if [ "$current" != "$target" ]; then
                echo "Ajustando zpool $prop: $current -> $target"
                zfs set "$prop=$target" zpool
              fi
            }

            ensure_prop compression zstd
            ensure_prop atime off
            ensure_prop xattr sa
            ensure_prop acltype posixacl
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
