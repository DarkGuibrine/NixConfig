{ ... }:
{
  hosts.Alfa.home =
    { inputs, pkgs, ... }:
    {
      home.packages = with pkgs; [
        # --- Apps sociais ---
        telegram-desktop
        thunderbird
        protonmail-desktop

        # --- jogos e Games ---
        faugus-launcher
        hydralauncher
        heroic
        prismlauncher
        ryubing
        protonplus
        mangohud_git
        mangojuice
        # goverlay

        # --- Area Dev ---
        nil
        nixd
        nodejs
        python3
        dig
        uv
        bun
        lmstudio
        godot
        vinegar
        opencode-desktop
        inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.default # Google Antigravity 2.0 Base App
        inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-ide # Google Antigravity IDE
        inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli # Google Antigravity CLI (agy)
        antigravity-acp

        # --- Utilitários CLI ---
        fastfetch
        tree
        unrar
        wlr-randr
        pmbootstrap
        fd
        ripgrep

        # --- Apps de video e torrent ---
        vlc
        qbittorrent
        jellyfin-desktop
        pear-desktop
        shiru

        # --- Monitoramento de Sistema ---
        cpu-x
        mission-center

        # --- VPN ---
        proton-vpn

        # --- Inputs ---
        inputs.optiscaler-client.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      programs.zed-editor.enable = true;
      programs.opencode.enable = true;

      programs.mpv = {
        enable = true;
        config = {
          hwdec = "vaapi-copy";
          hwdec-codecs = "h264,hevc";
        };
      };
    };
}
