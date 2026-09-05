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

  # --- Geração do color scheme KDE (espelha modules/kde/hm.nix do Stylix) ---
  # Em DEs sem Plasma (Umbriel) a ativação do módulo KDE
  # (plasma-apply-lookandfeel) é pulada, então nada grava o <slug>.colors em
  # ~/.local/share/color-schemes, e o user-environment do NixOS não expõe
  # share/color-schemes (pathsToLink fixo). O Dolphin lê o ColorScheme do
  # kdeglobals e busca <slug>.colors nos dirs de dados -> não acha -> usa padrão.
  # Instalamos o arquivo no local que o KColorSchemeManager busca primeiro.
  mkColorTriple =
    name:
    lib.concatStringsSep "," (
      map (v: c."${name}-rgb-${v}") [
        "r"
        "g"
        "b"
      ]
    );

  mkColorMapping =
    num:
    let
      hex = "base0${lib.toHexString num}";
    in
    {
      name = hex;
      value = mkColorTriple hex;
    };

  colors' = builtins.listToAttrs (map mkColorMapping (lib.range 0 15));

  kdecolors = with colors'; {
    BackgroundNormal = base00;
    BackgroundAlternate = base01;
    DecorationFocus = base0D;
    DecorationHover = base0D;
    ForegroundNormal = base05;
    ForegroundActive = base05;
    ForegroundInactive = base05;
    ForegroundLink = base05;
    ForegroundVisited = base05;
    ForegroundNegative = base08;
    ForegroundNeutral = base0D;
    ForegroundPositive = base0B;
  };

  scheme = {
    General = {
      ColorScheme = slug;
      Name = c.scheme;
    };

    "ColorEffects:Disabled" = {
      ColorEffect = 0;
      ColorAmount = 0;
      ContrastEffect = 1;
      ContrastAmount = 0.5;
      IntensityEffect = 0;
      IntensityAmount = 0;
    };

    "ColorEffects:Inactive" = {
      ColorEffect = 0;
      ColorAmount = 0;
      ContrastEffect = 1;
      ContrastAmount = 0.5;
      IntensityEffect = 0;
      IntensityAmount = 0;
    };

    "Colors:Window" = kdecolors;
    "Colors:View" = kdecolors;
    "Colors:Button" = kdecolors;
    "Colors:Tooltip" = kdecolors;
    "Colors:Complementary" = kdecolors;
    "Colors:Selection" =
      kdecolors
      // (with colors'; {
        BackgroundNormal = base0D;
        BackgroundAlternate = base0D;
        ForegroundNormal = base00;
        ForegroundActive = base00;
        ForegroundInactive = base00;
        ForegroundLink = base00;
        ForegroundVisited = base00;
      });

    WM = with colors'; {
      activeBlend = base0A;
      activeBackground = base00;
      activeForeground = base05;
      inactiveBlend = base03;
      inactiveBackground = base00;
      inactiveForeground = base05;
    };
  };

  formatValue = value: if lib.isBool value then if value then "true" else "false" else toString value;

  formatSection =
    path: data:
    let
      header = lib.concatStrings (map (p: "[${p}]") path);
      formatChild = name: formatLines (path ++ [ name ]);
      children = lib.mapAttrsToList formatChild data;
      partitioned = lib.partition lib.isString children;
      directChildren = partitioned.right;
      indirectChildren = partitioned.wrong;
    in
    lib.optional (directChildren != [ ]) header ++ directChildren ++ lib.flatten indirectChildren;

  formatLines =
    path: data:
    if lib.isAttrs data then formatSection path data else "${lib.last path}=${formatValue data}";

  formatConfig = data: lib.concatStringsSep "\n" (formatLines [ ] data) + "\n";
in
{
  xdg.dataFile."color-schemes/${slug}.colors" = {
    force = true;
    text = formatConfig scheme;
  };

  # O módulo stylix.targets.kde já instala share/color-schemes/<slug>.colors no
  # profile, mas numa sessão wlroots nada grava o [General] ColorScheme que o KDE
  # lê para escolher o scheme (no Plasma isso é feito pelo plasma-apply-lookandfeel).
  # Só apontamos o nome derivado do scheme.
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
