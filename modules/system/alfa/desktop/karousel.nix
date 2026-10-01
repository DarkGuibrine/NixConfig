{
  config,
  lib,
  ...
}:
{
  hosts.Alfa.home = lib.mkIf (config.desktop == "kde") (
    { pkgs, ... }:
    let
      karousel = pkgs.kdePackages.karousel;
      geometryChange = pkgs.kwin-script-geometry-change;
    in
    {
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
    }
  );
}
