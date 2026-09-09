{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    inputs.stylix.nixosModules.stylix
  ];

  # Qt platform theme nativo do KDE: apps KDE (Dolphin) e apps Qt genéricos
  # (qBittorrent, qalculate, ...) leem o color scheme/fontes via kdeglobals,
  # sem depender de qt5ct/qt6ct/kvantum. O módulo NixOS `qt` (enable +
  # platformTheme "kde") gera QT_QPA_PLATFORMTHEME=kde, adiciona
  # kdePackages.plasma-integration (kio/systemsettings) ao perfil de sistema e
  # define o QT_PLUGIN_PATH perfil-relativo, então todo app Qt enxerga o
  # plugin "kde".
  qt = {
    enable = true;
    platformTheme = "kde";
  };

  stylix = {
    enable = true;
    autoEnable = true;
    polarity = "dark";
    # Foto real do usuário, mantida no repo (independente de ~/Downloads).
    # O Noctalia usa o mesmo arquivo via conf/HM/DE/noctalia.nix (wallpaper).
    image = ../../stylix/wallpaper.jpg;
    #base16Scheme = ../../stylix/tokyo-night-moon.yaml;
    #base16Scheme = ../../stylix/tokyo-night-moon-light.yaml; # tema claro (Moon Light)
    base16Scheme = ../../stylix/tokyo-night.yaml; # Tokyo Night (Night) original
    #base16Scheme = ../../stylix/monochrome.yaml;            # Monochrome

    opacity = {
      applications = 0.95;
      popups = 0.95;
      terminal = 0.8;
    };

    # target qt desligado (nos dois lados): o módulo `qt` do Home Manager se
    # auto-habilita com a integração NixOS->HM (nixosConfig != null) e forçaria
    # platformTheme=qtct + style=kvantum + Base16Kvantum, que sobrescreveria o
    # QT_QPA_PLATFORMTHEME=kde acima e não tematiza KColorScheme (Dolphin).
    # O tema KDE/Qt é gerenciado pelo stylix.targets.kde (TokyoNight.colors +
    # kdeglobals) em conf/HM/DE/umbriel.nix.
    targets = {
      qt.enable = lib.mkForce false;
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
      serif = {
        package = pkgs.nerd-fonts.ubuntu-sans;
        name = "UbuntuSans Nerd Font";
      };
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

}
