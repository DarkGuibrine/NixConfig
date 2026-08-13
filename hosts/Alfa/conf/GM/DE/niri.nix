{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    #./dms.nix
    ./noctalia.nix
    inputs.niri.nixosModules.niri
    inputs.noctalia-greeter.nixosModules.default
  ];

  nixpkgs.overlays = [ inputs.niri.overlays.niri ];
  programs.niri = {
    enable = true;
    package = pkgs.niri-unstable;
  };

  services.dbus.enable = true;
  security.polkit.enable = true;
  systemd.user.services.niri-flake-polkit.enable = false;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
    ];
    config.common = {
      default = "*";
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
    };
  };

  programs.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "niri";
      keyboard.layout = "us";
    };
  };

  services.greetd = {
    settings = {
      initial_session = {
        command = "niri-session";
        user = "gui"; # auto-login on first start, no password required
      };
    };
  };

}
