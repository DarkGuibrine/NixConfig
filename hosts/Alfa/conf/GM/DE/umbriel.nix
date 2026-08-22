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

  # Secret Service (D-Bus org.freedesktop.secrets) para apps guardarem senhas.
  # Sem GDM, o login keyring não destrava sozinho; na primeira vez pede senha.
  services.gnome.gnome-keyring.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];

  # Backend de portal do Umbriel (ScreenCast/Screenshot). O wlr fica como
  # fallback para interfaces não cobertas (FileChooser etc.).
  xdg.portal = {
    enable = true;
    extraPortals = [
      inputs.umbriel-portal.packages.${pkgs.system}.default
      pkgs.xdg-desktop-portal-wlr
    ];
    config.common = {
      default = "*";
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
    };
    config.umbriel = {
      default = "*";
      "org.freedesktop.impl.portal.ScreenCast" = "umbriel";
      "org.freedesktop.impl.portal.Screenshot" = "umbriel";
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
