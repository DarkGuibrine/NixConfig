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
      # Desktop -> inputs externos que ele exige.
      desktopInputs = {
        niri = [
          "niri"
          "noctalia-greeter"
        ];
        umbriel = [
          "umbriel"
          "noctalia-greeter"
        ];
        hyprland = [ "noctalia-greeter" ];
        mango = [
          "mangowm"
          "noctalia-greeter"
        ];
      };
      inputHint = {
        niri = "modules/system/alfa/desktop/niri.nix";
        umbriel = "modules/system/alfa/desktop/umbriel.nix";
        mangowm = "modules/system/alfa/desktop/mango.nix";
        "noctalia-greeter" = "modules/system/alfa/desktop/noctalia.nix";
      };
      required = desktopInputs.${config.desktop} or [ ];
      missing = builtins.filter (name: !(builtins.hasAttr name inputs)) required;
      describe = name: "  - ${name} (declare em ${inputHint.${name} or "flake-file.inputs"})";
    in
    if missing != [ ] then
      throw ''
        Desktop '${config.desktop}' selecionado, mas falta(m) input(s) externo(s):
        ${lib.concatStringsSep "\n" (map describe missing)}

        Rode `nix run .#write-flake` antes do rebuild.
      ''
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
            # useUserPackages deixa o `nix profile install` do usuário escrever
            # fora do home-manager; o switch seguinte pode remover o que foi
            # instalado à mão.
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.${host.homeUser}.imports = [ host.home ];
          };
        }
      ) config.hosts;
}
