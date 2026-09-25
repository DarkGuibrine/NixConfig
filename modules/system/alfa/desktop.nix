{ lib, ... }:
{
  options.desktop = lib.mkOption {
    type = lib.types.enum [
      "kde"
      "gnome"
      "cosmic"
      "niri"
      "mango"
      "noctalia"
      "umbriel"
      "hyprland"
    ];
    default = "kde";
    description = "Desktop environment / window manager ativo no Alfa.";
  };
}
