{
  config,
  lib,
  ...
}:
let
  shellDesktops = [
    "niri"
    "umbriel"
    "hyprland"
  ];
in
{
  hosts.Alfa.nixos = lib.mkIf (builtins.elem config.desktop shellDesktops) (
    {
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.noctalia-greeter.nixosModules.default ];

      security.polkit.enable = true;
      services.dbus.enable = true;

      programs.xwayland.enable = true;
      programs.kdeconnect.enable = true;

      environment.systemPackages = [ pkgs.dgop ];

      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          user.default = "gui";
          keyboard.layout = "us";
        };
      };
    }
  );
}
