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
    # Só entram no enum valores com displayManager + compositor em
    # desktop/<nome>.nix — sem par, o host fica sem login gráfico.
    description = "Desktop environment / window manager ativo no Alfa.";
  };
}
