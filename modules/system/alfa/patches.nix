{ ... }:
{
  flake-file.inputs = {
    ksv-cachyos-settings-nixos.url = "github:vivekanandan-ks/ksv-cachyos-settings-nixos";
    ksv-cachyos-settings-nixos.inputs.nixpkgs.follows = "nixpkgs";
    ksv-cachyos-settings-nixos.inputs.treefmt-nix.follows = "treefmt-nix";
  };

  hosts.Alfa.nixos =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.ksv-cachyos-settings-nixos.nixosModules.default
      ];

      cachyos.settings = {
        enable = true;
        enableAll = false;
        enableGaming = true;
        systemd.enable = true;
        tmpfiles.enable = true;
        modprobe.enable = true;
        udev.enable = true;
        audioPamLimits.enable = true;
        tools.enable = true;
        sysctl.enable = false;
        zram.enable = false;
      };

      environment.variables = {
        MESA_SHADER_CACHE_MAX_SIZE = "12G";
        GSK_RENDERER = "gl";
        NH_SHOW_ACTIVATION_LOGS = "1";
      };

      boot = {
        modprobeConfig.enable = true;
        kernelModules = [
          "tcp_bbr"
          "ntsync"
        ];
        kernelParams = [ "mitigations=off" ];
        kernel.sysctl = {
          "kernel.split_lock_mitigate" = 0;
          "kernel.unprivileged_userns_clone" = 1;
          "kernel.nmi_watchdog" = 0;
          "net.core.netdev_max_backlog" = 4096;
          "net.core.default_qdisc" = "fq";
          "fs.file-max" = 2097152;
          "net.ipv4.tcp_congestion_control" = "bbr";
          "vm.swappiness" = 100;
          "vm.vfs_cache_pressure" = 50;
          "vm.min_free_kbytes" = 1048576;
        };
      };

      services = {
        udev = {
          enable = true;
          extraRules = ''
            # atack shark — um symlink por device, senão o segundo HIDRAW falha.
            KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", SYMLINK+="xenta-mouse", TAG+="uaccess"
            KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa55", SYMLINK+="xenta-mouse-aux", TAG+="uaccess"

            # Akko Keyboard (WebHID)
            KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
            SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
          '';
        };

        # LACT (workstation.nix) deve ficar em modo somente monitoramento: se
        # gerenciar o governor, briga com o gamemode abaixo.
        scx = {
          enable = true;
          scheduler = "scx_lavd";
          package = pkgs.scx.full;
        };

        ananicy = {
          enable = true;
          package = pkgs.ananicy-cpp;
          rulesProvider = pkgs.ananicy-rules-cachyos;
        };
      };

      # Default do plasma6.nix (nixpkgs). Disputa o governor do gamemode.
      services.power-profiles-daemon.enable = lib.mkForce false;

      zramSwap = {
        enable = true;
        memoryPercent = 40;
        algorithm = "zstd";
      };

      # programs.gamemode fica em steam.nix (mesmo domínio de jogo).
    };
}
