{ config, lib, ... }:
{
  hosts.Alfa.nixos = lib.mkIf (config.desktop == "gnome") (
    { pkgs, ... }:
    {
      services = {
        displayManager.gdm.enable = true;
        desktopManager.gnome.enable = true;
        gnome.core-apps.enable = false;
        gnome.core-developer-tools.enable = false;
        gnome.games.enable = false;
        udev.packages = [ pkgs.gnome-settings-daemon ];
      };

      environment.systemPackages = with pkgs; [
        gnomeExtensions.blur-my-shell
        gnomeExtensions.dash-to-dock
        gnomeExtensions.just-perfection
        gnomeExtensions.arc-menu
        gnomeExtensions.appindicator
        gnomeExtensions.valent
        gnomeExtensions.forge
        gnomeExtensions.clipboard-indicator
        gnomeExtensions.media-controls
        gnomeExtensions.sound-output-device-chooser
        gnomeExtensions.quick-settings-audio-panel
        xdg-desktop-portal-gnome
        valent
        gnome-tweaks
        gnome-shell
        gnome-extension-manager
        refine
        alacarte
        dconf
      ];
      environment.gnome.excludePackages = with pkgs; [
        gnome-tour
        gnome-user-docs
      ];

      qt = {
        enable = true;
        platformTheme = "gnome";
        style = "adwaita-dark";
      };

      programs.kdeconnect = {
        enable = true;
        package = pkgs.valent;
      };
    }
  );

  hosts.Alfa.home = lib.mkIf (config.desktop == "gnome") {
    dconf.enable = true;
  };
}
