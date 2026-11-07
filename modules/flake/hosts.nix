{
  config,
  lib,
  inputs,
  ...
}:
{
  options.hosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          system = lib.mkOption {
            type = lib.types.str;
            description = "Plataforma do host (ex.: x86_64-linux).";
          };
          nixos = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
            description = "Módulos NixOS do host, mesclados de todas as features.";
          };
          home = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
            description = "Módulos home-manager do host (via submódulo NixOS).";
          };
          homeUser = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Usuário do home-manager; null desliga o HM no host.";
          };
        };
      }
    );
    default = { };
  };

  config.flake.nixosConfigurations = lib.mapAttrs (
    _name: host:
    inputs.nixpkgs.lib.nixosSystem {
      inherit (host) system;
      specialArgs = { inherit inputs; };
      modules = [
        inputs.sops-nix.nixosModules.sops
        host.nixos
      ]
      ++ lib.optionals (host.homeUser != null) [
        inputs.home-manager.nixosModules.home-manager
        {
          # useUserPackages deixa o `nix profile install` do usuário escrever
          # fora do home-manager; o switch seguinte pode remover o que foi
          # instalado à mão.
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            users.${host.homeUser}.imports = [ host.home ];
          };
        }
      ];
    }
  ) config.hosts;
}
