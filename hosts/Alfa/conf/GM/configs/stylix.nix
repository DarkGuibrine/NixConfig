{ config, lib, inputs, pkgs, ... }:
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  # Qt nativo do KDE: Dolphin e apps Qt leem kdeglobals via
  # kdePackages.plasma-integration. Não usar qtct/kvantum aqui.
  qt = {
    enable = true;
    platformTheme = "kde";
  };

  stylix = {
    enable = true;
    autoEnable = true; # tematiza automaticamente todo target instalado
    polarity = "dark";

    # FONTE ÚNICA DE VERDADE: HM herda tudo (followSystem é padrão).
    # Não redeclare image/base16Scheme no Home Manager.
    # Coloque seu wallpaper em hosts/Alfa/conf/GM/wallpaper.jpg e troque
    # a linha abaixo por: image = ./wallpaper.jpg;
    image = config.lib.stylix.pixel "base00";
    imageScalingMode = "fill";
    base16Scheme = ./../../stylix/tokyo-night-moon.yaml;

    # Para trocar de tema, troque só esta linha. Exemplos testados:
    # ./../../stylix/tokyo-night.yaml;
    # ./../../stylix/tokyo-night-moon-light.yaml;
    # ./../../stylix/monochrome.yaml;
    # "${pkgs.base16-schemes}/share/themes/tokyo-night-dark.yaml";
    # "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
    # "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
    # Para gerar paleta do wallpaper automaticamente, comente base16Scheme.

    override = {
      # Ajustes finos opcionais (exemplo: fundo um pouco mais escuro):
      # base00 = "1a1b26";
    };

    opacity = {
      applications = 0.95;
      desktop = 1.0;
      popups = 0.95;
      terminal = 0.85;
    };

    targets = {
      # Boot / login: deixe o Stylix tematizar junto (desligue se usar
      # outro tema de grub/plymouth manualmente).
      grub.enable = true;
      plymouth.enable = true;
      # Desligado: qtct/kvantum sobrescreveria QT_QPA_PLATFORMTHEME=kde
      # e não tematiza KColorScheme (Dolphin). KDE/Qt vem do targets.kde.
      qt.enable = lib.mkForce false;
      # GNOME tem módulo próprio; só ativa se o GDM/GNOME estiver instalado.
      gnome.enable = true;
      gtk.enable = true;
    };

    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    fonts = {
      serif = config.stylix.fonts.sansSerif; # uniforme: serif = sans
      sansSerif = {
        package = pkgs.nerd-fonts.ubuntu-sans;
        name = "UbuntuSans Nerd Font";
      };
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sizes = {
        applications = 10;
        desktop = 10;
        popups = 10;
        terminal = 11;
      };
    };
  };

  # Herança NixOS -> Home Manager explícita (padrão, mas deixa claro
  # que o HM segue o sistema; overrides por usuário vão no HM).
  stylix.homeManagerIntegration = {
    autoImport = true;
    followSystem = true;
  };
}
