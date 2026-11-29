{ config, lib, ... }:
{
  home.desktop-gnome = lib.mkIf (config.desktop == "gnome") {
    dconf.enable = true;
  };
}
