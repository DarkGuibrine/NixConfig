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
    #./thunar.nix
    #./proxmox.nix
  ];
}
