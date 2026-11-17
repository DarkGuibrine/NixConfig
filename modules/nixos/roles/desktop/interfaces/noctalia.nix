{ config, lib, ... }:
let
  isNoctaliaDesktop = builtins.elem config.desktop [
    "umbriel"
    "hyprland"
    "niri"
    "mango"
  ];
in
{
  roles.desktop.nixos = lib.mkIf isNoctaliaDesktop (
    {
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.noctalia.nixosModules.default ];

      programs.noctalia = {
        enable = true;
        recommendedServices.enable = true;
      };

      services = {
        power-profiles-daemon.enable = lib.mkDefault true;
        upower.enable = true;
        udev.packages = [ pkgs.ddcutil ];
      };

      environment.systemPackages = [ pkgs.ddcutil ];
    }
  );
}
