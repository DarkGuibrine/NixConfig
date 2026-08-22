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
  };

  services.dbus.enable = true;
  security.polkit.enable = true;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];

  # Umbriel inclui seu próprio backend de portal (xdg-desktop-portal-umbriel).
  # Mantém o wlr como fallback para FileChooser/etc. em apps que não usam o backend.
  xdg.portal = {
    enable = true;
    extraPortals = [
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
