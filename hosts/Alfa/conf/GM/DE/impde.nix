{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  programs.mango.enable = true;
	
  imports = [
    #./cosmic.nix
    #./gnome.nix
    #./kde.nix
    #./WMs/niri.nix
<<<<<<< HEAD
    ./WMs/mango.nix
=======
    inputs.mangowm.nixosModules.mango
>>>>>>> d3efcba (.)
  ];

}
