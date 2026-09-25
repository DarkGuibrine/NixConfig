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

  config.flake-file.inputs = {
    nixpkgs.follows = "chaotic/nixpkgs";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  config.flake.nixosConfigurations =
    let
      requiredInput = {
        niri = "niri";
        mango = "mangowm";
        sinty = "singularity-desktop";
        dms = "dms";
      };
      inputHint = {
        niri = "declare `niri` em flake-file.inputs no módulo desktop/niri.nix";
        mango = "declare `mangowm` em flake-file.inputs no módulo desktop/mango.nix";
        sinty = "declare `singularity-desktop` em flake-file.inputs no módulo desktop/sinty.nix";
        dms = "declare `dms`/`quickshell` em flake-file.inputs no módulo desktop/dms.nix";
      };
    in
    if
      builtins.hasAttr config.desktop requiredInput
      && !(builtins.hasAttr requiredInput.${config.desktop} inputs)
    then
      throw "Desktop '${config.desktop}' selecionado mas o input correspondente está ausente: ${inputHint.${config.desktop}} antes do rebuild."
    else
      lib.mapAttrs (
        _name: host:
        inputs.nixpkgs.lib.nixosSystem {
          inherit (host) system;
          specialArgs = { inherit inputs; };
          modules = [
            host.nixos
            inputs.home-manager.nixosModules.home-manager
          ]
          ++ lib.optional (host.homeUser != null) {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.${host.homeUser}.imports = [ host.home ];
          };
        }
      ) config.hosts;
}
