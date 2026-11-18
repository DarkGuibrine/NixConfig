{
  config,
  lib,
  inputs,
  ...
}:
let
  roleModuleType = lib.types.submodule {
    options = {
      nixos = lib.mkOption {
        type = lib.types.deferredModule;
        default = { };
        description = "Módulo NixOS compartilhado pelo perfil/role.";
      };
      home = lib.mkOption {
        type = lib.types.deferredModule;
        default = { };
        description = "Módulo Home Manager compartilhado pelo perfil/role.";
      };
    };
  };

  repoOverlays = import ../../overlays { inherit inputs; };

  # Usa o binário pré-compilado `pkgs.deploy-rs` do nixpkgs (cache.nixos.org)
  # combinado com a `lib` do input `deploy-rs`, evitando compilar Rust do zero.
  deployLibFor =
    system:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      deployPkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.deploy-rs.overlays.default
          (_self: super: {
            deploy-rs = {
              inherit (pkgs) deploy-rs;
              inherit (super.deploy-rs) lib;
            };
          })
        ];
      };
    in
    deployPkgs.deploy-rs.lib;

  # Memoriza uma única avaliação do nixpkgs por arquitetura suportada.
  deployLibs = lib.genAttrs config.systems deployLibFor;
in
{
  options = {
    common = {
      nixos = lib.mkOption {
        type = lib.types.deferredModule;
        default = { };
        description = "Módulo NixOS base aplicado automaticamente a todos os hosts.";
      };
      home = lib.mkOption {
        type = lib.types.deferredModule;
        default = { };
        description = "Módulo Home Manager base aplicado a todos os hosts com homeUser.";
      };
    };

    roles = lib.mkOption {
      type = lib.types.attrsOf roleModuleType;
      default = { };
      description = "Perfis reutilizáveis (ex.: desktop, dev, gaming, docker) selecionáveis por host.";
    };

    hosts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = {
              system = lib.mkOption {
                type = lib.types.str;
                description = "Plataforma do host (ex.: x86_64-linux, aarch64-linux).";
              };
              roles = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                description = "Lista de roles/perfis (config.roles.<nome>) ativados neste host.";
              };
              homeUser = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Usuário do home-manager; null desliga o HM no host.";
              };
              monitor = {
                name = lib.mkOption {
                  type = lib.types.str;
                  default = "DP-1";
                  description = "Nome do output principal no Wayland (ex.: DP-1, eDP-1, HDMI-A-1).";
                };
                width = lib.mkOption {
                  type = lib.types.int;
                  default = 1920;
                  description = "Largura em pixels do monitor principal.";
                };
                height = lib.mkOption {
                  type = lib.types.int;
                  default = 1080;
                  description = "Altura em pixels do monitor principal.";
                };
                refresh = lib.mkOption {
                  type = lib.types.int;
                  default = 144;
                  description = "Taxa de atualização inteira (Hz) do monitor principal.";
                };
                mode = lib.mkOption {
                  type = lib.types.str;
                  default = "1920x1080@143.981000";
                  description = "Modo completo WxH@Hz usado pelo compositor.";
                };
              };
              deploy = {
                enable = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "Se verdadeiro, exporta o host em flake.deploy.nodes para o deploy-rs.";
                };
                hostname = lib.mkOption {
                  type = lib.types.str;
                  default = name;
                  description = "Hostname ou IP (ex.: via malha NetBird) para conexão SSH do deploy-rs.";
                };
                sshUser = lib.mkOption {
                  type = lib.types.str;
                  default = if config.hosts.${name}.homeUser != null then config.hosts.${name}.homeUser else "nixos";
                  description = "Usuário SSH usado pelo deploy-rs.";
                };
                user = lib.mkOption {
                  type = lib.types.str;
                  default = "root";
                  description = "Usuário que ativa o perfil no destino.";
                };
                remoteBuild = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Compila diretamente na máquina remota (útil para arquiteturas diferentes como aarch64).";
                };
                interactiveSudo = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "Solicita senha do sudo-rs interativamente ao ativar o perfil.";
                };
                fastConnection = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Ativa otimização de cópia rápida para links locais/LAN.";
                };
                sshOpts = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                  description = "Argumentos extras repassados ao cliente SSH pelo deploy-rs.";
                };
              };
              nixos = lib.mkOption {
                type = lib.types.deferredModule;
                default = { };
                description = "Módulos NixOS específicos do host.";
              };
              home = lib.mkOption {
                type = lib.types.deferredModule;
                default = { };
                description = "Módulos home-manager específicos do host (via submódulo NixOS).";
              };
            };
          }
        )
      );
      default = { };
    };
  };

  config = {
    perSystem =
      { system, ... }:
      {
        checks =
          let
            nodesForSystem = lib.filterAttrs (
              name: _: config.hosts.${name}.system == system
            ) config.flake.deploy.nodes;
          in
          deployLibs.${system}.deployChecks (config.flake.deploy // { nodes = nodesForSystem; });
      };

    flake = {
      nixosConfigurations = lib.mapAttrs (
        _name: host:
        let
          roleNixosModules = map (role: config.roles.${role}.nixos) host.roles;
          roleHomeModules = map (role: config.roles.${role}.home) host.roles;
          sharedSpecialArgs = {
            inherit inputs;
            inherit (config) inventory;
            hostMonitor = host.monitor;
            hostUser = host.homeUser;
          };
        in
        inputs.nixpkgs.lib.nixosSystem {
          inherit (host) system;
          specialArgs = sharedSpecialArgs;
          modules = [
            { nixpkgs.overlays = [ repoOverlays ]; }
            inputs.sops-nix.nixosModules.sops
            inputs.nix-topology.nixosModules.default
            config.common.nixos
          ]
          ++ roleNixosModules
          ++ [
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
                extraSpecialArgs = sharedSpecialArgs;
                users.${host.homeUser}.imports = [
                  config.common.home
                ]
                ++ roleHomeModules
                ++ [
                  host.home
                ];
              };
            }
          ];
        }
      ) config.hosts;

      deploy = {
        magicRollback = true;
        autoRollback = true;
        nodes = lib.mapAttrs (name: host: {
          inherit (host.deploy)
            hostname
            sshUser
            user
            remoteBuild
            interactiveSudo
            fastConnection
            sshOpts
            ;
          profiles.system.path =
            deployLibs.${host.system}.activate.nixos
              config.flake.nixosConfigurations.${name};
        }) (lib.filterAttrs (_: host: host.deploy.enable) config.hosts);
      };

      # Alvos multi-arquitetura planos para avaliação paralela (`nix-eval-jobs --flake .#hydraJobs`)
      hydraJobs =
        (lib.mapAttrs' (
          name: _:
          lib.nameValuePair "nixos-${name}"
            config.flake.nixosConfigurations.${name}.config.system.build.toplevel
        ) config.hosts)
        // (lib.concatMapAttrs (
          name: host:
          lib.optionalAttrs (host.homeUser != null) {
            "home-${name}-${host.homeUser}" =
              config.flake.nixosConfigurations.${name}.config.home-manager.users.${host.homeUser}.home.activationPackage;
          }
        ) config.hosts);
    };
  };
}
