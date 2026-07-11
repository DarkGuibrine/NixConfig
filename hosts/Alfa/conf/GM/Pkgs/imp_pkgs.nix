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
    ./hermes.nix
    #./thunar.nix
    #./proxmox.nix
  ];
}
