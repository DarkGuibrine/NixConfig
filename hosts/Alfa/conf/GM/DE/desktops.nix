{ lib, ... }:
let
  # Mapa unificado de desktops disponíveis
  desktops = {
    kde = {
      system = ./kde.nix;
      home = ../../HM/DE/kde.nix;
    };
    gnome = {
      system = ./gnome.nix;
      home = ../../HM/DE/gnome.nix;
    };
    cosmic = {
      system = ./cosmic.nix;
      home = ../../HM/DE/cosmic.nix;
    };
    sinty = {
      system = ./sinty.nix;
      home = ../../HM/DE/sinty.nix;
    };
    niri = {
      system = ./niri.nix;
      home = ../../HM/DE/niri.nix;
    };
    mango = {
      system = ./mango.nix;
      home = ../../HM/DE/mango.nix;
    };
    noctalia = {
      system = ./noctalia.nix;
      home = ../../HM/DE/noctalia.nix;
    };
    umbriel = {
      system = ./umbriel.nix;
      home = ../../HM/DE/umbriel.nix;
    };
    dms = {
      system = ./dms.nix;
      home = ../../HM/DE/dms.nix;
    };
    caelestia = {
      system = ./caelestia.nix;
      home = ../../HM/DE/caelestia.nix;
    };
    hyprland = {
      system = ./hyprland.nix;
      home = ../../HM/DE/hyprland.nix;
    };
  };
in
{
  inherit desktops;
  validNames = lib.attrNames desktops;
}
