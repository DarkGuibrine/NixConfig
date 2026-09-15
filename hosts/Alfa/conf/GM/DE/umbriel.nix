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

  environment.systemPackages = with pkgs; [
    dgop
  ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordless-sync-users = [ "gui" ];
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

  services.greetd = {
    settings = {
      initial_session = {
        command = "start-umbriel";
        user = "gui"; # auto-login on first start, no password required
      };
    };
  };

}
