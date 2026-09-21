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

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
  ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "umbriel";
      user.default = "gui";
      keyboard.layout = "us";
      appearance = {
        theme_mode = "dark";
        font_family = config.stylix.fonts.sansSerif.name;
        wallpaper = {
          path = "${config.stylix.image}";
          fill_mode = "crop";
        };
      };
    };
  };

  # Auto-login no boot + greeter nas próximas vezes: o greetd roda
  # initial_session uma vez (entra direto) e depois cai no greeter
  # (default_session do módulo noctalia-greeter) ao sair da sessão.
  services.greetd.settings.initial_session = {
    command = "start-umbriel";
    user = "gui";
  };
}
