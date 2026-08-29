{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Dolphin/KDE no wlroots não acha o scheme do Stylix que fica no store, então
  # geramos o .colors em ~/.local/share/color-schemes A PARTIR DAS CORES do Stylix
  # (config.lib.stylix.colors). Assim ele segue o base16Scheme ativo (Moon Light/Dark)
  # sem nenhum RGB hardcoded, e o kdeglobals aponta pra ele. Vale para qualquer DE.
  xdg.dataFile."color-schemes/Stylix.colors".text =
    let
      c = config.lib.stylix.colors;
      hexDigit =
        x:
        let
          digits = "0123456789abcdef";
          find =
            i:
            if i >= 16 then
              0
            else if lib.substring i 1 digits == x then
              i
            else
              find (i + 1);
        in
        find 0;
      hexToRgb =
        h:
        let
          h' = lib.toLower (lib.removePrefix "#" h);
          byte = o: hexDigit (lib.substring o 1 h') * 16 + hexDigit (lib.substring (o + 1) 1 h');
        in
        "${toString (byte 0)},${toString (byte 2)},${toString (byte 4)}";
      bg = hexToRgb c.base00;
      bgAlt = hexToRgb c.base01;
      surface = hexToRgb c.base02;
      fg = hexToRgb c.base05;
      blue = hexToRgb c.base0D;
      red = hexToRgb c.base08;
      green = hexToRgb c.base0B;
      yellow = hexToRgb c.base0A;
    in
    ''
      [ColorEffects:Disabled]
      ColorAmount=0
      ColorEffect=0
      ContrastAmount=0.5
      ContrastEffect=1
      IntensityAmount=0
      IntensityEffect=0
      [ColorEffects:Inactive]
      ColorAmount=0
      ColorEffect=0
      ContrastAmount=0.5
      ContrastEffect=1
      IntensityAmount=0
      IntensityEffect=0
      [Colors:Button]
      BackgroundAlternate=${bgAlt}
      BackgroundNormal=${bg}
      DecorationFocus=${blue}
      DecorationHover=${blue}
      ForegroundActive=${fg}
      ForegroundInactive=${fg}
      ForegroundLink=${blue}
      ForegroundNegative=${red}
      ForegroundNeutral=${blue}
      ForegroundNormal=${fg}
      ForegroundPositive=${green}
      ForegroundVisited=${blue}
      [Colors:Complementary]
      BackgroundAlternate=${bgAlt}
      BackgroundNormal=${bg}
      DecorationFocus=${blue}
      DecorationHover=${blue}
      ForegroundActive=${fg}
      ForegroundInactive=${fg}
      ForegroundLink=${blue}
      ForegroundNegative=${red}
      ForegroundNeutral=${blue}
      ForegroundNormal=${fg}
      ForegroundPositive=${green}
      ForegroundVisited=${blue}
      [Colors:Selection]
      BackgroundAlternate=${blue}
      BackgroundNormal=${blue}
      DecorationFocus=${blue}
      DecorationHover=${blue}
      ForegroundActive=${bg}
      ForegroundInactive=${bg}
      ForegroundLink=${bg}
      ForegroundNegative=${red}
      ForegroundNeutral=${blue}
      ForegroundNormal=${bg}
      ForegroundPositive=${green}
      ForegroundVisited=${bg}
      [Colors:Tooltip]
      BackgroundAlternate=${bgAlt}
      BackgroundNormal=${bg}
      DecorationFocus=${blue}
      DecorationHover=${blue}
      ForegroundActive=${fg}
      ForegroundInactive=${fg}
      ForegroundLink=${blue}
      ForegroundNegative=${red}
      ForegroundNeutral=${blue}
      ForegroundNormal=${fg}
      ForegroundPositive=${green}
      ForegroundVisited=${blue}
      [Colors:View]
      BackgroundAlternate=${bgAlt}
      BackgroundNormal=${bg}
      DecorationFocus=${blue}
      DecorationHover=${blue}
      ForegroundActive=${fg}
      ForegroundInactive=${fg}
      ForegroundLink=${blue}
      ForegroundNegative=${red}
      ForegroundNeutral=${blue}
      ForegroundNormal=${fg}
      ForegroundPositive=${green}
      ForegroundVisited=${blue}
      [Colors:Window]
      BackgroundAlternate=${bgAlt}
      BackgroundNormal=${bg}
      DecorationFocus=${blue}
      DecorationHover=${blue}
      ForegroundActive=${fg}
      ForegroundInactive=${fg}
      ForegroundLink=${blue}
      ForegroundNegative=${red}
      ForegroundNeutral=${blue}
      ForegroundNormal=${fg}
      ForegroundPositive=${green}
      ForegroundVisited=${blue}
      [General]
      ColorScheme=Stylix
      Name=Stylix
      [WM]
      activeBackground=${bg}
      activeBlend=${yellow}
      inactiveBackground=${bg}
      inactiveBlend=${surface}
      inactiveForeground=${fg}
    '';

  home.file.".config/kdeglobals" = {
    force = true;
    text = ''
      [General]
      ColorScheme=Stylix
      TerminalApplication=kitty
      [Icons]
      Theme=Papirus-Dark
      [UiSettings]
      ColorScheme=Stylix
    '';
  };
}
