{
  flake.modules.homeManager.desktop-media =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        jellyfin-desktop
        pear-desktop
        qbittorrent
        vlc

        cpu-x
        mission-center
      ];

      programs = {
        cava.enable = true;

        # Zero-copy VA-API DMA-BUF direto na GPU Intel Arc B570 em Wayland
        mpv = {
          enable = true;
          config = {
            hwdec = "vaapi";
            hwdec-codecs = "all";
          };
        };
      };
    };
}
