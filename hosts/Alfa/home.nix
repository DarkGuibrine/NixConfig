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
  };

  programs = {
    fish.enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  mods = {
    kitty.enable = true;
    mango.enable = false;
    flakePath = "/etc/nixos";
  };

}
