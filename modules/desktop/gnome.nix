_: {
  flake.modules.nixos.desktop-gnome =
    { pkgs, ... }:
    {
      services = {
        displayManager.gdm.enable = true;
        desktopManager.gnome.enable = true;
        gnome = {
          core-apps.enable = false;
          core-developer-tools.enable = false;
          games.enable = false;
        };
        udev.packages = [ pkgs.gnome-settings-daemon ];
      };

      environment = {
        systemPackages = with pkgs; [
          gnomeExtensions.blur-my-shell
          gnomeExtensions.dash-to-dock
          gnomeExtensions.just-perfection
          gnomeExtensions.arc-menu
          gnomeExtensions.appindicator
          gnomeExtensions.valent
          gnomeExtensions.forge
          gnomeExtensions.clipboard-indicator
          gnomeExtensions.media-controls
          gnomeExtensions.quick-settings-audio-panel
          xdg-desktop-portal-gnome
          valent
          gnome-tweaks
          gnome-extension-manager
          refine
        ];
        gnome.excludePackages = with pkgs; [
          gnome-tour
          gnome-user-docs
        ];
      };

      qt = {
        enable = true;
        platformTheme = "gnome";
        style = "adwaita-dark";
      };

      programs.kdeconnect = {
        enable = true;
        package = pkgs.valent;
      };
    };
  flake.modules.homeManager.desktop-gnome = {
    dconf.enable = true;

    # Alvos do Stylix que só existem no GNOME.
    stylix.targets = {
      gnome.enable = true;
      forge.enable = true;
    };
  };
}
