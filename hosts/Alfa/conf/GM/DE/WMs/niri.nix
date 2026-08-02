{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    #./dms.nix
    ./noctalia.nix
    inputs.niri.nixosModules.niri
  ];

  nixpkgs.overlays = [ inputs.niri.overlays.niri ];
  programs.niri = {
    enable = true;
    package = pkgs.niri-unstable;
  };


  services.dbus.enable = true;
  security.polkit.enable = true;
  systemd.user.services.niri-flake-polkit.enable = false;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];

  xdg.portal = {
    enable = true;
    config = {
      niri."org.freedesktop.impl.portal.FileChooser" = "gtk";
      niri.default = "gnome";
      common.default = "gnome";
      obs.default = "gnome";
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

  #xdg.portal = {
  #enable = true;
  #extraPortals = [
  #pkgs.xdg-desktop-portal-gnome
  #pkgs.xdg-desktop-portal-gtk
  #pkgs.xdg-desktop-portal-wlr
  #  ];
  #  config.common.default = "*";
  #};
  #
  #

}
