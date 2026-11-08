{ config, lib, ... }:
let
  isCosmic = config.desktop == "cosmic";
in
{
  roles.desktop = {
    nixos = lib.mkIf isCosmic (
      { pkgs, ... }:
      {
        services = {
          displayManager.cosmic-greeter.enable = true;
          desktopManager.cosmic = {
            enable = true;
            xwayland.enable = true;
            showExcludedPkgsWarning = false;
          };
          system76-scheduler.enable = true;
        };

        environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = 1;

        programs.kdeconnect.enable = true;

        xdg.portal = {
          enable = true;
          extraPortals = [ pkgs.xdg-desktop-portal-cosmic ];
          config.common.default = "*";
        };
      }
    );

    home = lib.mkIf isCosmic {
      home.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = "1";
    };
  };
}
