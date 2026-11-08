{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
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
          autonotify = true;
        };

        zfs = {
          autoScrub.enable = true;
          trim.enable = true;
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
      };

      zramSwap = {
        enable = true;
        memoryPercent = 40;
        algorithm = "zstd";
      };
    };
}
