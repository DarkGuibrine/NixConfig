{
  pkgs,
  config,
  lib,
  ...
}:
{

  imports = [
    ./conf/HM/imp.nix
    ./conf/HM/configs/kitty/kitty.nix
  ];

  home = {
    stateVersion = "25.11";
    fileOverlapResolution = "override";
    pointerCursor.enable = true;
  };

  programs.fish.enable = true;

}
