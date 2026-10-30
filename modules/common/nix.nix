{ inputs, ... }:
let
  common =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # Configuração do Nix (lix)
      nix = {
        package = pkgs.lixPackageSets.latest.lix;
        nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
        registry = {
          nixpkgs.flake = inputs.nixpkgs;
        };
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-experimental-features = lib.mkDefault [ "flake-self-attrs" ];
          accept-flake-config = true;
          trusted-users = [
            "root"
            "@wheel"
          ];
          # 0/auto = detecta automaticamente. Remover qualquer um dos dois
          # regride para 1 (builds serializados), porque esse é o default do Nix.
          cores = lib.mkDefault 0;
          max-jobs = lib.mkDefault "auto";
          warn-dirty = false;
          builders-use-substitutes = true;
          http-connections = 50;
          download-buffer-size = 134217728; # 128 MB
        };
      };

      # nixpkgs - Permitir pacotes unfree
      nixpkgs.config.allowUnfree = true;

      nixpkgs.overlays = [
        (_final: prev: {
          pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
            (_pyFinal: pyPrev: {
              fastmcp-slim = pyPrev.fastmcp-slim.override {
                mcp = pyPrev.mcp_1;
              };
            })
          ];
        })
      ];

      # nh - NixOS Helper
      programs.nh = {
        enable = true;
        clean.enable = true;
        clean.extraArgs = "--keep-since 8d --keep 7";
        flake = "/etc/nixos";
      };

      # nix-ld - Dynamic linker para binários não-Nix
      programs.nix-ld.enable = true;
    };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}
