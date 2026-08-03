{
  lib,
  ...
}:
let
  # ==========================================================
  #   INTERFACE GRÁFICA ATIVA — troque aqui o nome da DE/WM
  #   Opções: kde | gnome | cosmic | sinty | niri | mango
  #           noctalia | dms
  #   As demais não são nem importadas (não carregam dependências).
  # ==========================================================
  desktop = "niri";

  desktopModule =
    {
      kde = ./kde.nix;
      gnome = ./gnome.nix;
      cosmic = ./cosmic.nix;
      sinty = ./sinty.nix;
      niri = ./niri.nix;
      mango = ./mango.nix;
      noctalia = ./noctalia.nix;
      dms = ./dms.nix;
    }
    .${desktop};
in
{
  imports = [ desktopModule ];
}
