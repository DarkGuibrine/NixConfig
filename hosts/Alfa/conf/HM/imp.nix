{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./configs/cfhome.nix
    ./configs/stylix.nix
    ./configs/zen.nix
    ./configs/nixcord.nix
    ./pkgs/pkgs.nix
    ./DE/impde.nix
  ];
}
