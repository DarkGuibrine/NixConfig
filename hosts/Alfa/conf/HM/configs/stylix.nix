# Complemento Home Manager do Stylix.
# REGRA: não redeclare enable/image/base16Scheme/fonts aqui — tudo é
# herdado do módulo NixOS (followSystem). Este arquivo contém SÓ
# ajustes por-usuário/targets HM.
{ config, lib, pkgs, ... }:
let
  # Fonte única de verdade (mesmo arquivo do system + HM/DE/impde.nix).
  desktop = (import ../../GM/DE/active.nix).desktop;
  # No Plasma real o System Settings / plasma-apply-lookandfeel gerencia
  # ~/.config/kdeglobals — o workaround abaixo (pensado pro Umbriel, sem
  # Plasma) mascararia essas chaves e seria sobrescrito a cada switch.
  isPlasma = desktop == "kde";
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
    # Plasma: o target oficial aplica color-scheme + look-and-feel via
    # plasma-apply-lookandfeel. Não mexer em kwinrc/buttons por aqui —
    # isso é papel do plasma-manager ou do System Settings.
    kde = {
      enable = isPlasma;
      useWallpaper = true;
      plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
    };
    # Qt nativo do KDE (Dolphin/Qt leem kdeglobals via plasma-integration).
    # Nunca ligar qt5ct/kvantum no Plasma — sobrescreve QT_QPA_PLATFORMTHEME
    # e quebra o KColorScheme.
    qt.enable = lib.mkForce false;
    # Apps GTK/CSD (Firefox/Zen, Telegram, etc.) precisam do tema GTK do
    # Stylix mesmo no Plasma, senão ficam claros/quebrados.
    gtk.enable = true;
    noctalia.enable = desktop == "noctalia" || desktop == "umbriel";
    kitty.enable = true;
    # Waybar só existe fora do Plasma (niri/umbriel/hyprland). No KDE,
    # tematizar à toa gera ~/.config/waybar morto e confunde.
    waybar.enable = !isPlasma;
    # CLI / TUI instalados (autoEnable já pegaria, explícito garante):
    fish.enable = true;
    starship.enable = true;
    fzf.enable = true;
    btop.enable = true;
    mpv.enable = true;
    mangohud.enable = true;
    lazygit.enable = true;
    # Editores/ferramentas instalados:
    zed.enable = true;
    opencode.enable = true;
    # enableCss/profileNames ficam em configs/zen.nix (não duplicar aqui —
    # duas definições de enableCss dariam erro de merge). Se os botões
    # minimizar/maximizar do Zen sumirem, ponha enableCss=false lá.
    zen-browser.enable = true;
  };

  # Workaround SÓ fora do Plasma: duplica o .colors e o mínimo do
  # kdeglobals nos paths que o KColorScheme/KConfig sempre leem
  # (~/.local/share e ~/.config). No KDE o target oficial já resolve.
  xdg.dataFile = lib.mkIf (!isPlasma) {
    "color-schemes/${slug}.colors".text = fmtTop {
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
  };

  # Só as chaves que selecionam o scheme + ícones. Fontes, widgetStyle e
  # LookAndFeelPackage continuam vindo do XDG_CONFIG_DIRS do Stylix.
  xdg.configFile = lib.mkIf (!isPlasma) {
    "kdeglobals".text = ''
    [General]
    ColorScheme=${slug}
    [UiSettings]
    ColorScheme=${slug}
    [Icons]
    Theme=Papirus-Dark
  '';
  };

  # Garante QT_QPA_PLATFORMTHEME=kde mesmo se o módulo NixOS `qt` não
  # exportar na sessão do Umbriel (greetd -> start-umbriel).
  # No KDE o módulo NixOS já exporta — não forçar aqui.
  home.sessionVariables = lib.mkIf (!isPlasma) {
    QT_QPA_PLATFORMTHEME = lib.mkDefault "kde";
  };
}
