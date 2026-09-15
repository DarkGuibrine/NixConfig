{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  # Fonte única: mapa unificado em GM/DE/desktops.nix (campos { system, home }).
  inherit (import ../../GM/DE/desktops.nix { inherit lib; }) desktops;

  # Lê o desktop ativo (mesmo arquivo do system)
  desktop = (import ../../GM/DE/active.nix).desktop;

  # Validação
  validDesktops = lib.attrNames desktops;
  validation = lib.assertMsg (builtins.hasAttr desktop desktops) "Desktop '${desktop}' inválido. Opções: ${lib.concatStringsSep " " validDesktops}";

  selectedHome = builtins.seq validation (
    lib.optional (builtins.pathExists desktops.${desktop}.home) desktops.${desktop}.home
  );
in
{
  imports = selectedHome;
}
