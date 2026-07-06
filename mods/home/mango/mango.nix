{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.mods.mango;
in
{
  options.mods.mango = {
    enable = lib.mkEnableOption "Mango";
    package = lib.mkOption {
      type = lib.types.package;
      default = inputs.mangowm.packages.${pkgs.system}.mango;
      description = "The Mango package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    xdg = {
      configFile = {
        "mango/config.conf".source = ./config.conf;
        "mango/binds.conf".source = ./binds.conf;
        "mango/auto_start.conf".source = ./auto_start.conf;
        "mango/noctalia.conf".source = ./noctalia.conf;
      };

      portal = {
        enable = true;
        config.mango = {
          "default" = [
            "gtk"
            "kde"
          ];
          "org.freedesktop.impl.portal.FileChooser" = "kde";
          "org.freedesktop.impl.portal.Inhibit" = "none";
          "org.freedesktop.impl.portal.ScreenCast" = "wlr";
          "org.freedesktop.impl.portal.Screenshot" = "wlr";
        };
        extraPortals = with pkgs; [
          kdePackages.xdg-desktop-portal-kde
          xdg-desktop-portal-gtk
          xdg-desktop-portal-wlr
        ];
      };
    };
  };
}
