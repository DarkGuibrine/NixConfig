{ ... }:
{
  hosts.Alfa.home =
    { pkgs, ... }:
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
        goverlay
        protonplus

        zed-editor
        lmstudio
        nil
        nixd
        nodejs
        python3
        dig
        uv
        bun

        kitty
        fastfetch
        btop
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
      ];

      programs.mpv = {
        enable = true;
        config = {
          hwdec = "vaapi-copy";
          hwdec-codecs = "h264,hevc";
        };
      };
    };
}
