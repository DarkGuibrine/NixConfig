{
  lib,
  ...
}:
{
  home.desktop-theme = _: {
    stylix = {
      # Com autoEnable = false, desativamos todos os alvos por padrão.
      # Isso elimina blacklist manual, evita alvos quebrados/depreciados
      # e dá controle explícito sobre o que é estilizado.
      autoEnable = false;

      targets = {
        # Alvos de Sistema e Desktop
        font-packages.enable = true;
        fontconfig.enable = true;
        x11.enable = true;
        gtk = {
          enable = true;
          flatpakSupport.enable = true;
        };
        gtksourceview.enable = true;
        kde = {
          # Todos os compositores usam apps Qt; só o Plasma aplica o look-and-feel.
          enable = true;
          useWallpaper = lib.mkDefault false;
        };

        # Terminal & Shell
        kitty.enable = true;
        fish.enable = true;
        starship.enable = true;
        fzf.enable = true;
        vivid.enable = true;

        # Utilitários CLI / TUI & Agentes IA
        btop.enable = true;
        bat.enable = true;
        lazygit.enable = true;
        opencode.enable = true;
        yazi.enable = true;
        zellij.enable = true;
        cava = {
          enable = true;
          rainbow.enable = true;
        };

        # GUI Apps & Mídia (`mangohud` permanece desligado pois o layout custom é gerenciado em `gaming/home.nix`)
        zen-browser.enable = true;
        zed.enable = true;
        mpv.enable = true;
        nixcord.enable = true;
      };
    };
  };
}
