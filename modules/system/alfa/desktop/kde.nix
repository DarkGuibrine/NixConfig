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
        kdePackages.filelight
        kdePackages.qtmultimedia
        kdePackages.kcalc
        kdePackages.krdp
        kdePackages.accounts-qt
        kdePackages.kweathercore
        kdePackages.plasma-browser-integration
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

  hosts.Alfa.home = lib.mkIf (config.desktop == "kde") (
    { pkgs, ... }:
    let
      karousel = pkgs.kdePackages.karousel;
      geometryChange = pkgs.kwin-script-geometry-change;
    in
    {
      home.sessionVariables = {
        PROTON_ENABLE_WAYLAND = "1";
        DXVK_HDR = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
        SDL_VIDEODRIVER = "wayland";
      };

      # KWin Scripts e Efeitos
      home.packages = [
        karousel
        geometryChange
      ];

      home.file = {
        ".local/share/kwin/scripts/karousel" = {
          source = "${karousel}/share/kwin/scripts/karousel";
          recursive = true;
        };
        ".local/share/kwin/effects/kwin4_effect_geometry_change" = {
          source = "${geometryChange}/share/kwin/effects/kwin4_effect_geometry_change";
          recursive = true;
        };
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
    }
  );
}
