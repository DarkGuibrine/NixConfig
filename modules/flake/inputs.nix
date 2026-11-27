# Use `nix run .#write-flake` (ou o atalho `flakeadd`) quando alterar inputs aqui.
{ inputs, lib, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.treefmt-nix.flakeModule
  ]
  ++ lib.optional (inputs ? git-hooks) inputs.git-hooks.flakeModule;

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  flake-file = {
    description = "NixConfig - Desktop Alfa + VPS omega";

    outputs = ''
      inputs:
      inputs.flake-parts.lib.mkFlake { inherit inputs; } {
        imports = [
          (inputs.import-tree ./modules)
          (inputs.import-tree ./hosts)
        ];
      }
    '';

    inputs = {
      # Nixpkgs base (segue chaotic para manter paridade de cache com kernel/mesa)
      nixpkgs = {
        url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
        follows = "chaotic/nixpkgs";
      };

      # Chaotic-Nyx (kernel CachyOS, ZFS CachyOS, Mesa-git, Proton-CachyOS…)
      chaotic = {
        url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
        inputs.home-manager.follows = "home-manager";
      };

      # Home Manager & CLI Index
      home-manager = {
        url = "github:nix-community/home-manager/master";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      nix-index-database = {
        url = "github:nix-community/nix-index-database";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Infraestrutura core do Flake
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs";
      };
      flake-file.url = "github:denful/flake-file";
      import-tree.url = "github:denful/import-tree";
      treefmt-nix = {
        url = "github:numtide/treefmt-nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Disko (particionamento declarativo do omega)
      disko = {
        url = "github:nix-community/disko";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Quadlet-nix (containers e redes Podman declarativos via systemd Quadlets no omega)
      quadlet-nix.url = "github:SEIAROTg/quadlet-nix";

      # Deploy-rs (deploy remoto multi-host com auto-rollback)
      deploy-rs = {
        url = "github:serokell/deploy-rs";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # ncro (proxy de cache binário: roteia narinfos para o upstream mais rápido)
      ncro = {
        url = "github:manic-systems/ncro";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Sops-nix (gerenciamento declarativo e seguro de segredos)
      sops-nix = {
        url = "github:Mic92/sops-nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Lanzaboote (Secure Boot com systemd-boot + UKI)
      lanzaboote = {
        url = "github:nix-community/lanzaboote";
        inputs = {
          nixpkgs.follows = "nixpkgs";
          pre-commit.follows = "git-hooks";
        };
      };

      # Git-hooks.nix (pre-commit hooks integrados ao treefmt e statix)
      git-hooks = {
        url = "github:cachix/git-hooks.nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Nix-topology (diagramas automáticos de rede/infraestrutura)
      nix-topology = {
        url = "github:oddlama/nix-topology";
        inputs = {
          flake-parts.follows = "flake-parts";
          nixpkgs.follows = "nixpkgs";
        };
      };

      # Ambientes gráficos / Window managers (mantêm seu nixpkgs quando usam Cachix próprio)
      niri.url = "git+https://codeberg.org/BANanaD3V/niri-nix";
      umbriel.url = "github:noctalia-dev/umbriel/cachix";
      mangowm = {
        url = "github:mangowm/mango";
        inputs = {
          flake-parts.follows = "flake-parts";
          nixpkgs.follows = "nixpkgs";
        };
      };

      # Temas / Shell UI
      stylix = {
        url = "github:nix-community/stylix";
        inputs = {
          flake-parts.follows = "flake-parts";
          nixpkgs.follows = "nixpkgs";
        };
      };
      noctalia.url = "github:noctalia-dev/noctalia/cachix";
      noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
      # Mantém o nixpkgs próprio do Luciole (gdk-pixbuf pinado para Glycin 2.1 + Cachix noctalia)
      luciole.url = "github:noctalia-dev/luciole";

      # Gaming & Otimizações
      aagl = {
        url = "github:ezKEa/aagl-gtk-on-nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      latencydevil = {
        url = "github:psygreg/latencydevil";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      optiscaler-client = {
        url = "github:Optiscaler-Client/Optiscaler-Client";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Apps
      nixcord = {
        url = "github:4evy/nixcord";
        inputs = {
          nixpkgs.follows = "nixpkgs";
          nixpkgs-packages.follows = "nixpkgs";
          nixpkgs-ci.follows = "nixpkgs";
          home-manager.follows = "home-manager";
          treefmt-nix.follows = "treefmt-nix";
        };
      };
      zen-browser = {
        url = "github:0xc000022070/zen-browser-flake";
        inputs = {
          nixpkgs.follows = "nixpkgs";
          home-manager.follows = "home-manager";
        };
      };
      antigravity-nix = {
        url = "github:jacopone/antigravity-nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      # Skill & CLI do Project Nox (temporariamente no branch do PR #14;
      # voltar para `github:ProjectNox-org/nox-extension-developer` após o merge)
      nox-extension-developer = {
        url = "github:ProjectNox-org/nox-extension-developer";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };
  };

  perSystem =
    { config, pkgs, ... }:
    lib.mkMerge [
      {
        packages = import ../../pkgs pkgs;

        # statix fica no devShell porque o caminho da config de lint no treefmt-nix
        # muda entre versões. Rodar sob demanda: `nix develop -c statix check .`
        treefmt = {
          projectRootFile = "flake.nix";
          programs = {
            nixfmt.enable = true;
            # Pega o que a revisão manual não pega: argumentos de função não usados.
            deadnix.enable = true;
          };
          settings.formatter.nixfmt.excludes = [
            "**/*hardware-configuration.nix"
          ];
        };

        devShells.default = pkgs.mkShell {
          shellHook = lib.optionalString (inputs ? git-hooks) config.pre-commit.devShell.shellHook;
          packages = with pkgs; [
            nh
            deploy-rs
            nixos-anywhere
            lixPackageSets.latest.nix-eval-jobs
            lixPackageSets.latest.nix-fast-build
            nix-output-monitor
            dix
            nvd
            nix-tree
            nil
            nixd
            nixfmt
            deadnix
            statix
            config.treefmt.build.wrapper
            mcp-nixos
            sops
            age
            ssh-to-age

            # Grafo estrutural do repositório (AGENTS.md § Protocolo de Contexto)
            graphify
            config.packages.graphify-nix
          ];
        };
      }
      (lib.optionalAttrs (inputs ? git-hooks) {
        # Git hooks automáticos (instala ao entrar no `nix develop` / `direnv`)
        pre-commit = {
          check.enable = true;
          settings.hooks = {
            treefmt.enable = true;
            statix.enable = true;
          };
        };
      })
    ];
}
