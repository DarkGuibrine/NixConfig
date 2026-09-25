{ config, lib, ... }:
{
  hosts.Alfa.nixos = lib.mkIf (config.desktop == "cosmic") (
    { pkgs, ... }:
    {
      services = {
        displayManager.cosmic-greeter.enable = true;
        desktopManager.cosmic.enable = true;
        desktopManager.cosmic.xwayland.enable = true;
        desktopManager.cosmic.showExcludedPkgsWarning = false;
        system76-scheduler.enable = true;
      };

      environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = 1;
      environment.systemPackages = with pkgs; [ ];
      environment.cosmic.excludePackages = with pkgs; [ ];
      programs.kdeconnect = {
        enable = true;
      };

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-cosmic ];
        config.common.default = "*";
      };

      programs.firefox.preferences = {
        "widget.gtk.libadwaita-colors.enabled" = false;
      };

      imports = [ ];
    }
  );

  hosts.Alfa.home = lib.mkIf (config.desktop == "cosmic") {
    home.sessionVariables = {
      COSMIC_DATA_CONTROL_ENABLED = "1";
    };
  };
}
