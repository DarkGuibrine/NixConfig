{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.mods.mango;
  mkOutOfStoreSymlink = path: pkgs.runCommandLocal "symlink" { } "ln -s ${path} $out";
in
{
  options.mods.mango = {
    enable = lib.mkEnableOption "Mango";
    package = lib.mkOption {
      type = lib.types.package;
      default = inputs.mangowm.packages.${pkgs.stdenv.hostPlatform.system}.mango;
      description = "The Mango package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    xdg = {
      configFile = {
        "mango/config.conf".source =
          mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/mango/config.conf";
        "mango/binds.conf".source =
          mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/mango/binds.conf";
        "mango/auto_start.conf".source =
          mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/mango/auto_start.conf";
        "mango/noctalia.conf".source =
          mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/mango/noctalia.conf";
        "mango/windowrule.conf".source =
          mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/mango/windowrule.conf";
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
