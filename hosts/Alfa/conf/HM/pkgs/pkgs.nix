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
    equibop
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
    inputs.mocktail.packages.${pkgs.stdenv.hostPlatform.system}.default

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
    intel-gpu-tools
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
    ddcutil
    ddcutil-service

    ## Captura / anotação (clipboard_image_action_command do Noctalia)
    satty

    ## Ecosistema Proton
    proton-vpn
    protonmail-bridge
    protonmail-bridge-gui
    protonmail-desktop

    ## Temas
    kdePackages.plasma-integration
  ];

  programs.mpv = {
    enable = true;
    config = {
      hwdec = "vaapi-copy";
      hwdec-codecs = "h264,hevc";
    };
  };
}
