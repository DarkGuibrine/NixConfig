{ config, lib, ... }:
{
  roles.desktop.nixos = lib.mkIf (config.desktop == "kde") (
    { pkgs, ... }:
    {
      services = {
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
        accounts-daemon.enable = true;
      };

      programs.kdeconnect.enable = true;
      security.pam.services.kwallet.enable = true;

      environment = {
        systemPackages = with pkgs; [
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

        plasma6.excludePackages = with pkgs.kdePackages; [
          elisa
        ];
      };

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
        config.common.default = "*";
      };
    }
  );
}
