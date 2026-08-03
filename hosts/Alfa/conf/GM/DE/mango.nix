{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.mango = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    # grim
    # slurp
    # wl-clipboard
    # wayfreeze
    #
  ];

  imports = [
    inputs.mangowm.nixosModules.mango
    ./noctalia.nix
  ];

}
