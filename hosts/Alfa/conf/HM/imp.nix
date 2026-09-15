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
    ./configs/hermes.nix
    ./configs/stylix.nix
    ./configs/zen.nix
    ./pkgs/pkgs.nix
    ./DE/impde.nix
  ];
}
