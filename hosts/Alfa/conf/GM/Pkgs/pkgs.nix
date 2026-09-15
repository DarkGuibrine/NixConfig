{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  ## Permitir pacotes não-livres
  # (allowUnfree está definido no nixhelper.nix)

  environment.systemPackages = with pkgs; [
    ## Streaming / mídia
    shiru

    ## Segurança / rede (NetBird é o overlay padrão; tailscale removido)
    netbird
    sunshine
    ookla-speedtest
    xapp
    php

    ## Remote desktop
    freerdp

    ## Containers
    docker-compose
    distrobox_git
    distroshelf

    ## Desenvolvimento
    gcc
    gnumake
    gitFull
    nh
    home-manager
    lazygit
    libva-utils
    vinegar
    opencode
    opencode-desktop
    cisco-packet-tracer_9

    ## Vulkan / gráficos
    vulkan-tools
    vulkan-utility-libraries

    ## Wine
    wine64Packages.staging
    winetricks
    winboat

    ## Sistema
    efibootmgr
    ethtool
    dmidecode
    i2c-tools
    usbutils
    xwayland-satellite
    android-tools
    scrcpy
    sshfs
    glib.bin
    pciutils
    kdePackages.partitionmanager
    # fwupd fica em pkgsconfig.nix (services.fwupd); qemu fica em virtualization.nix

    ## KDE / utilitários
    kdePackages.ark
    kdePackages.plasma-integration # plugin "kde" do Qt (lê kdeglobals do Stylix)
    loupe
    onlyoffice-desktopeditors

    ## RGB / captura (qemu fica em virtualization.nix)
    openrgb_git
    gpu-screen-recorder
  ];
  programs.gpu-screen-recorder.enable = true;

  imports = [
    inputs.aagl.nixosModules.default
  ];

  nix.settings = inputs.aagl.nixConfig;
  programs.anime-game-launcher.enable = true;

  nixpkgs.config = {
    # Lista explícita em vez de prefixo "electron" (evita puxar Electrons EOL com CVE).
    permittedInsecurePackages = [
      # "electron-33.4.11" # exemplo: descomente só o necessário p/ build atual
    ];
  };

}
