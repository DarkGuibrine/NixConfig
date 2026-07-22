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
    pointerCursor.enable = true;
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

}
