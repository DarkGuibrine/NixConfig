{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    ./configs/cfhome.nix
    ./configs/niri.nix
    ./pkgs/pkgs.nix
  ];
}
