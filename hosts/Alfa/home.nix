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
    stateVersion = "25.11";
    fileOverlapResolution = "override";
    pointerCursor.enable = true;
  };

  programs = {
    fish.enable = true;
  };

  mods = {
    kitty.enable = true;
    mango.enable = false;
    flakePath = "/etc/nixos";
  };

}
