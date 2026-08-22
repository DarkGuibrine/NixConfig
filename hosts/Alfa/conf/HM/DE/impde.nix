{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  # Mapa de módulos home-manager (DE-specific)
  homeModules = {
    kde = ./kde.nix;
    gnome = ./gnome.nix;
    cosmic = ./cosmic.nix;
    sinty = ./sinty.nix;
    niri = ./niri.nix;
    mango = ./mango.nix;
    noctalia = ./noctalia.nix;
    umbriel = ./umbriel.nix;
    dms = ./dms.nix;
  };

  # Lê o desktop ativo (mesmo arquivo do system)
  desktop = (import ../../GM/DE/active.nix).desktop;

  # Validação
  validDesktops = lib.attrNames homeModules;
  validation = lib.assertMsg (builtins.hasAttr desktop homeModules) "Desktop '${desktop}' inválido. Opções: ${lib.concatStringsSep " " validDesktops}";

  selectedHome = builtins.seq validation (
    lib.optional (builtins.pathExists homeModules.${desktop}) homeModules.${desktop}
  );
in
{
  imports = selectedHome;
}
