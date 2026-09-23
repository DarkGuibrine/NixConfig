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
    #telegram-desktop_git
    telegram-desktop
    pear-desktop
    # equibop vem do nixcord (configs/nixcord.nix) para o Stylix tematizar
    jellyfin-desktop

    ## Jogos
    faugus-launcher
    hydralauncher
    heroic
    prismlauncher
    ryubing
    mangohud_git
    mangojuice
    goverlay
    protonplus

    ## Desenvolvimento
    zed-editor
    lmstudio
    nil
    nixd
    nodejs
    python3
    dig
    uv
    bun

    ## Terminal / CLI
    kitty
    fastfetch
    btop
    nvtopPackages.intel
    # intel-gpu-tools fica no system (gpu.nix); ddcutil fica no system (noctalia.nix)
    tree
    wget
    unrar
    wlr-randr
    pmbootstrap
    thunderbird

    ## Multimídia
    vlc
    qbittorrent

    ## Sistema
    cpu-x
    mission-center

    ## Captura / anotação (clipboard_image_action_command do Noctalia)
    satty

    ## Ecosistema Proton
    proton-vpn
    protonmail-desktop

  ];

  programs.mpv = {
    enable = true;
    config = {
      hwdec = "vaapi-copy";
      hwdec-codecs = "h264,hevc";
    };
  };
}
