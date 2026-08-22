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
    telegram-desktop_git
    pear-desktop
    teams-for-linux
    #(discord.override { withEquicord = true; })
    equibop
    jellyfin-desktop

    ## Jogos
    faugus-launcher
    hydralauncher
    heroic
    prismlauncher
    ryubing
    xclicker
    mangojuice
    goverlay
    protonplus
    #lsfg-vk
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
    btop
    nvtopPackages.intel
    intel-gpu-tools
    tree
    wget
    unrar
    wlr-randr
    pmbootstrap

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
    #jq
  ];

  programs.mpv = {
    enable = true;
    config = {
      hwdec = "vaapi-copy";
      hwdec-codecs = "h264,hevc";
    };
  };
}
