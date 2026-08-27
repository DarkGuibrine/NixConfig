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
    ./pkgs/pkgs.nix
    ./DE/impde.nix
  ];
}
