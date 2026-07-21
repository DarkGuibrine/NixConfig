{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## pacotes home-manager
  home.packages = with pkgs; [
    ## Comunicação / social
    telegram-desktop
    pear-desktop
    teams-for-linux
    #(discord.override { withEquicord = true; })
    equibop
    jellyfin-desktop

    ## Jogos
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.faugus-launcher
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.hydralauncher
    heroic
    prismlauncher
    ryubing
    xclicker
    mangojuice
    goverlay
    mangohud
    protonplus
    #lsfg-vk
    inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.netbird
    #lsfg-vk-ui

    ## Desenvolvimento
    zed-editor
    lmstudio
    vscodium
    nil
    nixd
    nodejs
    python3
    godot
    dig
    uv
    bun

    ## Terminal / CLI
    kitty
    fastfetch
    btop-cuda
    tree
    wget
    git
    unrar
    wlr-randr

    ## Multimídia
    vlc
    qbittorrent
    easyeffects
    motrix

    ## Sistema
    cpu-x
    mission-center
    droidcam
    ddcutil
    ddcutil-service

    ## Temas / aparência
    #lxappearance
    #nwg-look
    #adw-gtk3
    kdePackages.qt6ct
    libsForQt5.qt5ct
    #gnome-themes-extra
    papirus-icon-theme
    #jq
  ];

  imports = [
    #./firefox.nix
    inputs.nur.modules.homeManager.default
  ];
  programs.mpv.enable = true;

  home.file =
    let
      protonPackages = with inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}; {
        "DW-Proton" = dwproton.steamcompattool;
        "Proton-CachyOS-v3" = proton-cachyos-v3.steamcompattool;
      };
    in
    lib.mkMerge (
      lib.mapAttrsToList (name: value: {
        ".local/share/Steam/compatibilitytools.d/${name}".source = value;
      }) protonPackages
    );
}
