{ config, lib, ... }:
{
  roles.desktop.home = lib.mkIf (config.desktop == "gnome") {
    dconf.enable = true;
  };
}
