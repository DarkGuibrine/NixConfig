{ config, lib, ... }:
{
  hosts.Alfa.nixos = lib.mkIf (config.desktop == "kde") (
    { pkgs, ... }:
    {
      services = {
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
      };

      programs.kdeconnect.enable = true;

      environment.systemPackages = with pkgs; [
        kdePackages.partitionmanager
        kdePackages.filelight
        kdePackages.qtmultimedia
        kdePackages.kcalc
        kdePackages.krdp
        kdePackages.accounts-qt
        kdePackages.kweathercore
        kdePackages.plasma-browser-integration
        kdePackages.kio
        kdePackages.kio-fuse
        kdePackages.kio-admin
        kdePackages.kio-extras
        kdePackages.kio-gdrive
        kdePackages.audiocd-kio
        kdePackages.kaccounts-providers
        kdePackages.kaccounts-integration
        kdePackages.signond
        kdePackages.signon-kwallet-extension
        kdePackages.qtwebengine
      ];

      services.accounts-daemon.enable = true;
      security.pam.services.kwallet.enable = true;

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        elisa
      ];

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
        config.common.default = "*";
      };
    }
  );

  hosts.Alfa.home = lib.mkIf (config.desktop == "kde") {
    # O Plasma não tinha isto (só hyprland/umbriel tinham).
    home.sessionVariables = {
      PROTON_ENABLE_WAYLAND = "1";
      DXVK_HDR = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      SDL_VIDEODRIVER = "wayland";
    };

    dconf.enable = true;
    dconf.settings = {
      "org/gnome/desktop/wm/preferences" = {
        button-layout = ":minimize,maximize,close";
      };
    };

    gtk.gtk3.extraConfig = {
      gtk-decoration-layout = ":minimize,maximize,close";
    };
    gtk.gtk4.extraConfig = {
      gtk-decoration-layout = ":minimize,maximize,close";
    };
  };
}
