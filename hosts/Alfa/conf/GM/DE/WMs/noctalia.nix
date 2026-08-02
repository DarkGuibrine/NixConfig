{ pkgs, inputs, ... }:
{

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };


  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "niri";
        user = "gui"; # auto-login on first start, no password required
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --cmd niri";
        user = "greeter";
      };
    };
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

  imports = [

  ];

}
