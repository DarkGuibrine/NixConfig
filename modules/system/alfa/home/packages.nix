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
        aseprite
        vinegar
        opencode-desktop

        # --- Utilizarios CLI ---
        kitty
        fastfetch
        nvtopPackages.intel
        tree
        wget
        unrar
        wlr-randr
        pmbootstrap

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

        # ---Stylix---
        bat
        delta
        eza
        fd
        ripgrep
        zoxide
        starship
        lazygit
        btop
        cava

        # --- Inputs---
        inputs.optiscaler-client.packages.${pkgs.system}.default
      ];

      programs.btop.enable = true;
      programs.zed-editor.enable = true;
      programs.lazygit.enable = true;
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
