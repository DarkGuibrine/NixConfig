_: {
  nixos.desktop-niri =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      services.greetd.settings.initial_session.command = "niri-session";

      imports = [ inputs.niri.nixosModules.niri-nix ];

      nixpkgs.overlays = [ inputs.niri.overlays.niri-nix ];

      programs.niri = {
        enable = true;
        package = pkgs.niri-unstable;
        useNautilus = false;
        withUWSM = false;
        withXDG = true;
      };

      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
        config.common = {
          default = "*";
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
      };

      services.displayManager.noctalia-greeter.settings.session.default = "niri";
    };
}
