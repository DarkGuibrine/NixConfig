# Complemento Home Manager do Stylix.
# REGRA: não redeclare enable/image/base16Scheme/fonts aqui — tudo é
# herdado do módulo NixOS (followSystem). Este arquivo contém SÓ
# ajustes por-usuário/targets HM.
{ config, lib, pkgs, ... }:
let
  c = config.lib.stylix.colors;
  # Mesmo slug do módulo KDE do Stylix: <slug>.colors.
  slug = lib.concatStrings (lib.filter lib.isString (builtins.split "[^a-zA-Z]" c.scheme));

  # Por que duplicar o que o target KDE já gera?
  # O target instala o .colors no profile (share/color-schemes) e o
  # kdeglobals via XDG_CONFIG_DIRS — ambos dependem das variáveis de
  # sessão do HM (XDG_DATA_DIRS/XDG_CONFIG_DIRS). No Umbriel (sem Plasma,
  # sem plasma-apply-lookandfeel) o Dolphin frequentemente não resolve
  # esses paths e cai no tema claro. Estes dois arquivos usam os paths
  # que o KColorScheme sempre lê primeiro: ~/.local/share e ~/.config.
  # O KConfig faz cascade, então chaves que só existem no XDG_CONFIG_DIRS
  # (fontes do Stylix etc.) continuam valendo.
  triple = name: lib.concatStringsSep "," (map (v: c."${name}-rgb-${v}") [ "r" "g" "b" ]);
  colors' = builtins.listToAttrs (
    map (num: {
      name = "base0${lib.toHexString num}";
      value = triple "base0${lib.toHexString num}";
    }) (lib.range 0 15)
  );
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
  fmt =
    path: data:
    if lib.isAttrs data then
      lib.concatStrings (map (p: "[${p}]") path)
      + "\n"
      + lib.concatStringsSep "\n" (lib.mapAttrsToList (n: fmt (path ++ [ n ])) data)
    else
      "${lib.last path}=${if lib.isBool data then (if data then "true" else "false") else toString data}";
  fmtTop = data: lib.concatStringsSep "\n" (lib.mapAttrsToList (n: fmt [ n ]) data) + "\n";
in
{
  stylix.targets = {
    kde = {
      enable = true;
      plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
    };
    qt.enable = lib.mkForce false; # espelha o lado NixOS (platformTheme kde)
    noctalia.enable = true;
    kitty.enable = true;
    waybar.enable = true;
    btop.enable = true;
    yazi.enable = true;
    lazygit.enable = true;
    zen-browser.enable = true;
  };

  xdg.dataFile."color-schemes/${slug}.colors".text = fmtTop {
    General = {
      ColorScheme = slug;
      Name = c.scheme;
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
  };

  # Só as chaves que selecionam o scheme + ícones. Fontes, widgetStyle e
  # LookAndFeelPackage continuam vindo do XDG_CONFIG_DIRS do Stylix.
  xdg.configFile."kdeglobals".text = ''
    [General]
    ColorScheme=${slug}
    [UiSettings]
    ColorScheme=${slug}
    [Icons]
    Theme=Papirus-Dark
  '';

  # Garante QT_QPA_PLATFORMTHEME=kde mesmo se o módulo NixOS `qt` não
  # exportar na sessão do Umbriel (greetd -> start-umbriel).
  home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkDefault "kde";
}
