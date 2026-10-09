{ ... }:
{
  hosts.Alfa.home =
    { inputs, pkgs, ... }:
    {
      home.packages = with pkgs; [
        telegram-desktop
        pear-desktop
        jellyfin-desktop

        faugus-launcher
        hydralauncher
        heroic
        prismlauncher
        ryubing
        mangohud_git
        mangojuice
        #goverlay
        protonplus
        aseprite

        lmstudio
        nil
        nixd
        nodejs
        python3
        dig
        uv
        bun
        godot

        kitty
        fastfetch
        nvtopPackages.intel
        tree
        wget
        unrar
        wlr-randr
        pmbootstrap
        thunderbird

        vlc
        qbittorrent

        cpu-x
        mission-center

        satty

        proton-vpn
        protonmail-desktop

        # Stylix integration tools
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

        # Optiscaler Client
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
