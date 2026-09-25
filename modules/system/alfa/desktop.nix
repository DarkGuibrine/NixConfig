{ lib, ... }:
{
  options.desktop = lib.mkOption {
    type = lib.types.enum [
      "kde"
      "gnome"
      "cosmic"
      "sinty"
      "niri"
      "mango"
      "noctalia"
      "umbriel"
      "hyprland"
      "dms"
    ];
    default = "kde";
    description = "Desktop environment / window manager ativo no Alfa.";
  };
}
