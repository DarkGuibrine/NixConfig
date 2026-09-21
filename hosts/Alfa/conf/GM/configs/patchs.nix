{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## CachyOS settings (modo seletivo: mantem teus sysctl/zram, pega o resto)
  ## CONFLITOS MAPEADOS (teu valor vence por prioridade, mas desativei p/ evitar drift):
  ## - vm.swappiness: teu 10 x upstream 100 (sysctl@990) / 150 (zram@980)
  ## - vm.vfs_cache_pressure: teu 200 x upstream 50
  ## - zramSwap.memoryPercent: teu 40 x upstream 100
  ## - ntsync em kernelModules: duplicado com modprobe.gaming (merge, ok)
  ## - udev extraRules: merge, ok (hidraw mantido)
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
    # Desligados de proposito: sysctl e zram usam teus valores abaixo
    sysctl.enable = false;
    zram.enable = false;
  };

  ## Variaveis de ambiente
  environment.variables = {
    MESA_SHADER_CACHE_MAX_SIZE = "12G";
    GSK_RENDERER = "gl";
    NH_SHOW_ACTIVATION_LOGS = "1";
  };

  ## Configuraçoes de boot para otimzar o kernel
  boot = {
    modprobeConfig.enable = true;
    kernelModules = [
      "tcp_bbr"
      "ntsync"
    ];
    # +5~10% em jogos CPU-bound; abre mão das mitigações Spectre/Meltdown.
    # Reverter: apagar a linha abaixo e rebuildar.
    kernelParams = [ "mitigations=off" ];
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
      # ~1 GiB de min_free_kbytes (antes calculado dinamicamente como 1% da RAM
      # via unit set-min-free-mem; valor estático elimina shell em toda boot).
      # Ajuste p/ ~1% da sua RAM se ela fugir muito de 100 GiB.
      "vm.min_free_kbytes" = 1048576;
    };
  };

  services = {
    udev = {
      enable = true;
      extraRules = ''
        # atack shark
        KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", SYMLINK+="xenta-mouse-hidraw", TAG+="uaccess"
        KERNEL=="hidraw*", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa55", SYMLINK+="xenta-mouse-hidraw", TAG+="uaccess"

        # Akko Keyboard (WebHID)
        KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", TAG+="uaccess"
      '';
    };

    # Scheduler sched_ext p/ menor latência de frame (kernel CachyOS suporta)
    scx = {
      enable = true;
      scheduler = "scx_lavd";
      package = pkgs.scx.full;
    };

    # Prioriza o jogo em CPU/IO automaticamente (regras CachyOS)
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

  };

  ## compressao e atime sao configurados nos datasets ZFS via zfs set

  ## confiuraçao da zram
  zramSwap = {
    enable = true;
    memoryPercent = 40;
    algorithm = "zstd";
  };

  ## Gamemode: garante governor performance + prioridade no jogo
  programs.gamemode.settings = {
    general.renice = 10;
    cpu.governor = "performance";
  };

}
