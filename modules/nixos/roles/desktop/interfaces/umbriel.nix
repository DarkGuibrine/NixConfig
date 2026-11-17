{ config, lib, ... }:
{
  roles.desktop.nixos = lib.mkIf (config.desktop == "umbriel") (
    { inputs, ... }:
    {
      imports = [ inputs.umbriel.nixosModules.default ];

      programs.umbriel.enable = true;

      services.displayManager.noctalia-greeter.settings.session.default = "umbriel";
    }
  );
}
