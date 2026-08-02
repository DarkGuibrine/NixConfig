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
    #./sinty.nix
    ./WMs/niri.nix
    #./WMs/mango.nix
  ];

}
