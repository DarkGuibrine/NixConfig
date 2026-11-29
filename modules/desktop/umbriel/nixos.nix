_: {
  nixos.desktop-umbriel =
    { inputs, ... }:
    {
      services.greetd.settings.initial_session.command = "start-umbriel";

      imports = [ inputs.umbriel.nixosModules.default ];

      programs.umbriel.enable = true;

      xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];

      services.displayManager.noctalia-greeter.settings.session.default = "umbriel";
    };
}
