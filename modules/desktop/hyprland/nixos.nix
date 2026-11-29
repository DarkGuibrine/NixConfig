_: {
  nixos.desktop-hyprland =
    { pkgs, ... }:
    {
      services.greetd.settings.initial_session.command = "uwsm start hyprland";

      programs.hyprland = {
        enable = true;
        package = pkgs.hyprland;
        withUWSM = true;
        xwayland.enable = true;
      };

      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config = {
          common."org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
          hyprland."org.freedesktop.impl.portal.ScreenCast" = "hyprland";
        };
      };

      services.displayManager.noctalia-greeter.settings.session.default = "hyprland";
    };
}
