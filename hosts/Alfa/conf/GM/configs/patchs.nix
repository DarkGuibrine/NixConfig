{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## Variaveis de ambiente
  environment.variables = {
    MESA_SHADER_CACHE_MAX_SIZE = "12G";
    NH_SHOW_ACTIVATION_LOGS = "1";
  };

  ## Configuraçoes de boot para otimzar o kernel
  boot = {
    modprobeConfig.enable = true;
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "kernel.split_lock_mitigate" = 0;
      "kernel.unprivileged_userns_clone" = 1;
      "kernel.nmi_watchdog" = 0;
      "net.core.netdev_max_backlog" = 4096;
      "net.core.default_qdisc" = "fq";
      "fs.file-max" = 2097152;
      "net.ipv4.tcp_congestion_control" = "bbr";
      "vm.swappiness" = 10;
      "vm.vfs_cache_pressure" = 200;
    };
  };

  services = {
    ## Limita o tamanho do journald
    journald.extraConfig = "SystemMaxUse=500M";

    ## Systemd OOMDaemon nativo (no lugar do earlyoom)
    udev = {
      enable = true;
      extraRules = ''
        # atack shark
        KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", MODE="0666", SYMLINK+="xenta-mouse-hidraw", TAG+="uaccess"
        KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa55", MODE="0666", SYMLINK+="xenta-mouse-hidraw", TAG+="uaccess"

        # Akko Keyboard (WebHID)
        KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", MODE="0666", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", MODE="0666", TAG+="uaccess"
      '';
    };

  };

  ## Systemd OOMDaemon nativo (no lugar do earlyoom)
  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
    enableUserSlices = true;
  };

  systemd.services.set-min-free-mem = {
    description = "Set vm.min_free_kbytes dynamically";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    serviceConfig = {
      User = "root";
      RemainAfterExit = true;
    };
    script = ''
      MEM_KB=$(${pkgs.coreutils}/bin/head -n1 /proc/meminfo | ${pkgs.coreutils}/bin/tr -dc '0-9')
      if [ -z "$MEM_KB" ] || [ "$MEM_KB" -eq 0 ]; then
        echo "Failed to calculate memory size" >&2
        exit 1
      fi
      TOTAL_MEM=$(( MEM_KB / 100 ))
      ${pkgs.sysctl}/bin/sysctl -w vm.min_free_kbytes=$TOTAL_MEM
    '';
  };

  ## compressao e atime sao configurados nos datasets ZFS via zfs set

  ## confiuraçao da zram
  zramSwap = {
    enable = true;
    memoryPercent = 40;
    algorithm = "zstd";
  };

}
