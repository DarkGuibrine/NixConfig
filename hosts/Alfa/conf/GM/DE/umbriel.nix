{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    ./noctalia.nix
    inputs.umbriel.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
  ];

  programs.umbriel = {
    enable = true;
    portalPackage = inputs.xdg-desktop-portal-umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

  services.dbus.enable = true;
  security.polkit.enable = true;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;

  services.gnome.gnome-keyring.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];


  programs.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "umbriel";
      keyboard.layout = "us";
    };
  };

  services.greetd = {
    settings = {
      initial_session = {
        command = "start-umbriel";
        user = "gui"; # auto-login on first start, no password required
      };
    };
  };

}
