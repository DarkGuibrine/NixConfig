{
  config,
  lib,
  pkgs,
  ...
}:
let
  c = config.lib.stylix.colors;
  # Mesma regra de slug do módulo KDE do Stylix: <slug>.colors (ex.: "Tokyo Night" -> TokyoNight.colors).
  slug = lib.concatStrings (lib.filter lib.isString (builtins.split "[^a-zA-Z]" c.scheme));
in
{
  # O módulo stylix.targets.kde já instala share/color-schemes/<slug>.colors no
  # profile (alcançável via XDG_DATA_DIRS), mas numa sessão wlroots nada grava o
  # [General] ColorScheme que o KDE lê para escolher o scheme (no Plasma isso é
  # feito pelo plasma-apply-lookandfeel). Só apontamos o nome derivado do scheme.
  xdg.configFile."kdeglobals" = {
    force = true;
    text = ''
      [General]
      ColorScheme=${slug}
      TerminalApplication=kitty
      [UiSettings]
      ColorScheme=${slug}
      [Icons]
      Theme=Papirus-Dark
    '';
  };
}
