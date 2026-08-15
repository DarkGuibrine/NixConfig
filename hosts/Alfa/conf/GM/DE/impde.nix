{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

let
  # Lê o desktop ativo do arquivo compartilhado
  desktop = (import ./active.nix).desktop;

  # Importa mapa unificado de desktops
  desktopsMap = (import ./desktops.nix { inherit lib; }).desktops;

  # Mapa de módulos system (NixOS)
  systemModules = lib.mapAttrs (name: attrs: attrs.system) desktopsMap;

  # Validação - força avaliação ANTES de acessar o attr
  validDesktops = lib.attrNames systemModules;
  validation = lib.assertMsg (builtins.hasAttr desktop systemModules) "Desktop '${desktop}' inválido. Opções: ${lib.concatStringsSep " " validDesktops}";

  selectedSystem = builtins.seq validation (systemModules.${desktop});
in
{
  imports = [
    ./options.nix
    selectedSystem
  ];

  # Define a opção para outros módulos consumirem
  nixos-desktop.active = desktop;
}
