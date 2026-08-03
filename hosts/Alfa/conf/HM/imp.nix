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
    ./DE/noctalia.nix
    ./DE/niri.nix
    ./pkgs/pkgs.nix
  ];
}
