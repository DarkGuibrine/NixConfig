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
    inputs.noctalia-greeter.nixosModules.default
  ];

  programs.hyprland = {
    enable = true;
    package = pkgs.hyprland;
    withUWSM = true; # UWSM sobe graphical-session.target (exigido pelo xdg-desktop-portal/punktfunk)
    xwayland.enable = true;
  };

  # FileChooser no GTK (xdph, instalado pelo módulo, não implementa).
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # FileChooser no GTK (xdph, instalado pelo módulo, não implementa).
  xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" = "gtk";
  # Punktfunk/Hyprland docs: com gtk + hyprland instalados, o xdg-desktop-portal
  # pode entregar o ScreenCast pro backend errado. Prende ScreenCast no xdph.
  xdg.portal.config.hyprland."org.freedesktop.impl.portal.ScreenCast" = "hyprland";

  services.dbus.enable = true;
  security.polkit.enable = true;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  environment.systemPackages = with pkgs; [
    dgop # hyprctl já vem no pacote hyprland
  ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "hyprland";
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

  # Auto-login no boot + greeter nas próximas vezes (mesmo esquema do niri/umbriel).
  services.greetd.settings.initial_session = {
    command = "uwsm start hyprland";
    user = "gui";
  };
}
