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

    ## Segurança / rede
    tailscale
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
    fwupd

    ## KDE / utilitários
    kdePackages.ark
    kdePackages.plasma-integration # plugin "kde" do Qt (lê kdeglobals do Stylix)
    loupe
    onlyoffice-desktopeditors

    ## RGB
    openrgb_git
    qemu
    gpu-screen-recorder
  ];
  programs.gpu-screen-recorder.enable = true;

  imports = [
    inputs.aagl.nixosModules.default
  ];

  nix.settings = inputs.aagl.nixConfig;
  programs.anime-game-launcher.enable = true;

  nixpkgs.config = {
    allowInsecurePredicate = pkg: lib.hasPrefix "electron" (pkg.pname or pkg.name or "");
  };

}
