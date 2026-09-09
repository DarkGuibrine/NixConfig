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
  # (qBittorrent, qalculate, ...) leem o color scheme/fontes do Stylix via
  # kdeglobals em vez de qt5ct/qt6ct/kvantum.
  # Requer kdePackages.plasma-integration como pacote de sistema (ver
  # conf/GM/Pkgs/pkgs.nix "## KDE / utilitários") para que o plugin "kde"
  # esteja disponível para todo app Qt.
  qt.platformTheme = lib.mkForce "kde";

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

    # targets.qt.platform = "qtct" (valor natural no nosso DE) + qt.platformTheme
    # "kde" acima: o Stylix ainda aplica o QStyle Breeze aos apps Qt e todo o
    # color/fonte vem do kdeglobals (target kde). Usar "kde" aqui também, além
    # de conflitar com o valor inferido pelo módulo, gera o aviso do módulo Qt
    # do Home Manager de que plataformas != qtct não são suportadas.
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
      sizes = {
        applications = 10;
        desktop = 10;
        popups = 10;
        terminal = 11;
      };
    };
  };

}
