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
    inputs.niri.nixosModules.niri-nix
    inputs.noctalia-greeter.nixosModules.default
  ];

  nixpkgs.overlays = [ inputs.niri.overlays.niri-nix ];
  programs.niri = {
    enable = true;
    package = pkgs.niri-unstable;
    useNautilus = true;
    withUWSM = false; # usa niri-session via greetd
    withXDG = true; # portais configurados pelo módulo + extras abaixo
  };

  services.dbus.enable = true;
  security.polkit.enable = true;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];

  # O módulo (withXDG) já adiciona gnome/gtk + configPackages;
  # aqui ficam apenas os extras que ele não cobre.
  xdg.portal = {
    extraPortals = [
      pkgs.xdg-desktop-portal-wlr
    ];
    config.common = {
      default = "*";
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
    };
  };

  services.displayManager.noctalia-greeter = {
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
