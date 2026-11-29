{ lib, ... }:
{
  nixos.desktop-mango =
    {
      hostMonitor,
      inputs,
      pkgs,
      ...
    }:
    {
      services.greetd.settings.initial_session.command = "mango";

      imports = [ inputs.mangowm.nixosModules.mango ];

      programs.mango.enable = true;

      environment.systemPackages = with pkgs; [ slurp ];

      xdg.portal = {
        enable = true;
        config.mango = {
          default = lib.mkForce [
            "gtk"
            "kde"
          ];
          "org.freedesktop.impl.portal.FileChooser" = "kde";
        };
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
        wlr = {
          enable = true;
          settings.screencast = {
            chooser_type = "none";
            output_name = hostMonitor.name;
          };
        };
      };

      services.displayManager.noctalia-greeter.settings.session.default = "mango";
    };
}
