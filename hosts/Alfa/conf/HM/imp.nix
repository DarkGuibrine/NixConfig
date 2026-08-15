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
    ./pkgs/pkgs.nix
    ./DE/impde.nix
  ];
}
