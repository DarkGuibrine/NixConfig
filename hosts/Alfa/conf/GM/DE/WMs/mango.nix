{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.mango = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    # grim
    # slurp
    # wl-clipboard
    # wayfreeze
    #
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
    ];
    config.common.default = "*";
  };

  imports = [
    inputs.mangowm.nixosModules.mango
    ./noctalia.nix
  ];

}
