{ lib, ... }:
{
  options.nixos-desktop = {
    active = lib.mkOption {
      type = lib.types.enum [
        "kde"
        "gnome"
        "cosmic"
        "sinty"
        "niri"
        "mango"
        "noctalia"
        "umbriel"
        "dms"
        "caelestia"
        "hyprland"
      ];
      default = "umbriel";
      description = "Desktop environment / window manager ativo no sistema";
      example = "niri";
    };
  };
}
