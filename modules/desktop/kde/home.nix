_: {
  home.desktop-kde =
    { pkgs, ... }:
    let
      inherit (pkgs.kdePackages) karousel;
      geometryChange = pkgs.kwin-script-geometry-change;
    in
    {
      home = {
        sessionVariables = {
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
          SDL_VIDEODRIVER = "wayland,x11";
        };

        packages = [
          karousel
          geometryChange
        ];

        file = {
          ".local/share/kwin/scripts/karousel" = {
            source = "${karousel}/share/kwin/scripts/karousel";
            recursive = true;
          };
          ".local/share/kwin/effects/kwin4_effect_geometry_change" = {
            source = "${geometryChange}/share/kwin/effects/kwin4_effect_geometry_change";
            recursive = true;
          };
        };
      };

      dconf = {
        enable = true;
        settings."org/gnome/desktop/wm/preferences".button-layout = ":minimize,maximize,close";
      };

      gtk = {
        gtk3.extraConfig.gtk-decoration-layout = ":minimize,maximize,close";
        gtk4.extraConfig.gtk-decoration-layout = ":minimize,maximize,close";
      };
      stylix.targets.kde = {
        useWallpaper = true;
        plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
      };
    };
}
