{
  config,
  lib,
  ...
}:
let
  desktop = config.desktop;
in
{
  flake-file.inputs = {
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";
  };

  hosts.Alfa.home =
    { inputs, pkgs, ... }:
    {
      imports = [
        inputs.zen-browser.homeModules.default
      ];

      programs.zen-browser = {
        enable = true;
        nativeMessagingHosts = lib.mkIf (desktop == "kde") [
          pkgs.kdePackages.plasma-browser-integration
        ];

        profiles = {
          "Default Profile" = {
            id = 0;
            isDefault = true;
            path = "bjp5ke27.Default Profile";
          };
        };
      };

      stylix.targets.zen-browser = {
        enableCss = true;
        profileNames = [ "Default Profile" ];
      };
    };
}
