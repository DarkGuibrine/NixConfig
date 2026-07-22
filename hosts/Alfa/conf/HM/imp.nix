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
    ./configs/stylix.nix
    ./pkgs/pkgs.nix
  ];
}
