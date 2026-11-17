{ config, lib, ... }:
{
  roles.desktop.home = lib.mkIf (config.desktop == "cosmic") {
    home.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = "1";
  };
}
