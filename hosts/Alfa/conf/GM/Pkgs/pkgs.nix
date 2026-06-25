{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  ## Permitir pacotes não-livres
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    ## Navegadores
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.my-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.hellium

    ## Streaming / mídia
    shiru
    inputs.my-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.hayase
    inputs.linux-wallpaper-engine.packages.${pkgs.stdenv.hostPlatform.system}.default
    linux-wallpaperengine

    ## Segurança / rede
    #bitwarden-desktop
    server-box
    tailscale
    netbird
    zerotierone
    cloudflared
    sunshine
    ookla-speedtest

    ## Remote desktop
    freerdp
    kdePackages.krdp

    ## Containers
    docker-compose
    distrobox
    distroshelf

    ## Desenvolvimento
    gcc
    gnumake
    gitFull
    nh
    home-manager
    lazygit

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

    ## KDE / utilitários
    kdePackages.partitionmanager
    kdePackages.ark
    loupe
    onlyoffice-desktopeditors

    ## Temas Qt
    adwaita-qt
    adwaita-qt6
    kdePackages.qt6ct
    libsForQt5.qt5ct

    ## RGB
    openrgb

    ## Hamachi
    haguichi
    logmein-hamachi
  ];
  programs.gpu-screen-recorder.enable = true;
  services.logmein-hamachi.enable = true;
  programs.haguichi.enable = true;

  imports = [
    inputs.aagl.nixosModules.default
    inputs.nur.modules.nixos.default
  ];

  nix.settings = inputs.aagl.nixConfig;
  programs.sleepy-launcher.enable = true;
  programs.anime-game-launcher.enable = true;

  nixpkgs.config.permittedInsecurePackages = [
    "electron-38.8.4"
    "electron-39.8.10"
  ];

}
