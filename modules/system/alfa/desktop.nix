{ lib, ... }:
{
  options.desktop = lib.mkOption {
    type = lib.types.enum [
      "kde"
      "gnome"
      "cosmic"
      "niri"
      "mango"
      "umbriel"
      "hyprland"
    ];
    default = "umbriel";
    description = "Desktop environment / window manager ativo no Alfa.";
  };
}
