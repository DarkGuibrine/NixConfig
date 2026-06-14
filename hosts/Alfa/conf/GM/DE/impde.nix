{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    #./cosmic.nix
    #./gnome.nix
    #./kde.nix
    ./WMs/niri.nix
    #./WMs/mango.nix
  ];

}
