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
    ## Navegadores
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default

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
    pciutils
    kdePackages.partitionmanager
    fwupd

    ## KDE / utilitários
    kdePackages.ark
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
