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
    inputs.mocktail.packages.${pkgs.stdenv.hostPlatform.system}.default

    ## Streaming / mídia
    shiru

    ## Segurança / rede
    #bitwarden-desktop
    server-box
    tailscale
    zerotierone
    cloudflared
    sunshine
    ookla-speedtest
    xapp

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
    bubblewrap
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
    mangohud_git

    ## KDE / utilitários
    kdePackages.ark
    loupe
    onlyoffice-desktopeditors

    ## Temas Qt
    #adwaita-qt
    #adwaita-qt6
    #kdePackages.qt6ct
    #libsForQt5.qt5ct

    ## RGB
    openrgb_git
    qemu
    gpu-screen-recorder

    ## Overlays
    # Wrapper: o binário nativo exige XDG_SESSION_TYPE p/ detectar o servidor
    # gráfico; sem ela ele falha com "window server detection failed".
    (pkgs.writeShellScriptBin "linux-wallpaperengine" ''
      #!${pkgs.bash}/bin/bash
      if [ -z "''${XDG_SESSION_TYPE:-}" ]; then
        if [ -n "''${WAYLAND_DISPLAY:-}" ]; then
          export XDG_SESSION_TYPE=wayland
        elif [ -n "''${DISPLAY:-}" ]; then
          export XDG_SESSION_TYPE=x11
        fi
      fi
      exec ${pkgs.linux-wallpaperengine}/bin/linux-wallpaperengine "$@"
    '')
  ];
  programs.gpu-screen-recorder.enable = true;

  imports = [
    inputs.aagl.nixosModules.default
  ];

  nix.settings = inputs.aagl.nixConfig;
  programs.sleepy-launcher.enable = true;
  programs.anime-game-launcher.enable = true;

  nixpkgs.config = {
    # Aceita qualquer electron marcado como inseguro: evita quebrar em updates
    # do nixpkgs (versões fixas no permittedInsecurePackages quebravam).
    allowInsecurePredicate = pkg: lib.hasPrefix "electron" (pkg.pname or pkg.name or "");
  };

}
