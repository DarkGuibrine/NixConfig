{ config, lib, ... }:
{
  nixos.desktop-umbriel = lib.mkIf (config.desktop == "umbriel") (
    { inputs, ... }:
    {
      imports = [ inputs.umbriel.nixosModules.default ];

      programs.umbriel.enable = true;

      xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];

      services.displayManager.noctalia-greeter.settings.session.default = "umbriel";
    }
  );
}
