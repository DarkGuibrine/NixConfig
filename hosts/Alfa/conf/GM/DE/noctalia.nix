{ pkgs, inputs, ... }:
{

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  services = {
    power-profiles-daemon.enable = true;
    upower.enable = true;
  };

  services.udev.packages = [ pkgs.ddcutil ];
  environment.systemPackages = [ pkgs.ddcutil ];

  imports = [

  ];

}
