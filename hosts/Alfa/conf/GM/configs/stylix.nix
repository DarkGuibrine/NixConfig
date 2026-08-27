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

  # Qt platform theme nativo do KDE: apps KDE (Dolphin) leem o color scheme
  # do Stylix (kdeglobals) em vez de usar qt5ct/qt6ct/kvantum.
  qt = {
    platformTheme = lib.mkForce "kde";
  };

  stylix = {
    enable = true;
    autoEnable = true;
    polarity = "light";
    #base16Scheme = ../../stylix/tokyo-night-moon.yaml;
    base16Scheme = ../../stylix/tokyo-night-moon-light.yaml; # tema claro (Moon Light)
    #base16Scheme = ../../stylix/tokyo-night.yaml;           # Tokyo Night (Night) original
    #base16Scheme = ../../stylix/monochrome.yaml;            # Monochrome

    targets = {
      qt = {
        enable = true;
        platform = "qtct";
      };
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
    };
  };

}
