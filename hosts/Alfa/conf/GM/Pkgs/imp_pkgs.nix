{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    ./pkgsconfig.nix
    ./pkgs.nix
    ./steam.nix
    ./dolphin.nix
  ];
}
