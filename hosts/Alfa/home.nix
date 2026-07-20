{
  pkgs,
  config,
  lib,
  ...
}:
{

  imports = [
    ./conf/HM/imp.nix
  ];

  home = {
    username = "gui";
    homeDirectory = "/home/gui";
    stateVersion = "25.11";
    fileOverlapResolution = "override";
  };


  programs = {
    home-manager.enable = true;
    fish.enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  mods = {
    kitty.enable = true;
    mango.enable = false;
    flakePath = "/etc/nixos";
  };

  #gtk = {
  #  enable = false;
  #  theme = {
  #    name = "Adwaita-dark";
  #    package = pkgs.gnome-themes-extra;
  #  };
  #  cursorTheme = {
  #    name = "Adwaita";
  #    # package = pkgs.Adwaita-awcursors;
  #  };
  #  gtk3.extraConfig = {
  #    gtk-application-prefer-dark-theme = 1;
  #    "gtk-cursor-theme-name" = "Adwaita";
  #  };
  #  gtk4.extraConfig = {
  #    gtk-application-prefer-dark-theme = 1;
  #    Settings = "gtk-cursor-theme-name=Adwaita";
  #  };
  #};

  #home.sessionVariables = {
  #  QT_QPA_PLATFORMTHEME = "kde";
  #};

  xdg.configFile."gtk-3.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/settings.ini".force = true;

}
