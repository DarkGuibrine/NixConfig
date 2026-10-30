{
  hosts.Alfa = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          kdePackages.kdenlive
          loupe
          onlyoffice-desktopeditors
        ];
      };

    home =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          # --- Vídeo, Música & Torrent ---
          jellyfin-desktop
          pear-desktop
          qbittorrent
          shiru
          vlc

          # --- Monitoramento Gráfico de Sistema ---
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
  };
}
