# Use o **nix run .#write-flake** quando adicionar algo aqui
{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.treefmt-nix.flakeModule
  ];

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  flake-file.description = "NixConfig - Desktop Alfa + VPS omega";

  flake-file.outputs = ''
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules)
  '';

  flake-file.inputs = {
    # Nixpkgs base (follows chaotic)
    nixpkgs = {
      url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
      follows = "chaotic/nixpkgs";
    };

    # Chaotic-Nyx (forces nixpkgs)
    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    };

    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Core flake infrastructure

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

    # Disko (for omega host)
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Desktop environments / Window managers
    niri.url = "git+https://codeberg.org/BANanaD3V/niri-nix";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    mangowm.url = "github:mangowm/mango";
    hyprland.url = "github:hyprwm/Hyprland";

    # Theming / UI
    stylix = {
      url = "github:nix-community/stylix";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";

    # Anime game launcher
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Apps
    nixcord = {
      url = "github:4evy/nixcord";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-packages.follows = "nixpkgs";
        nixpkgs-ci.follows = "nixpkgs";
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
    optiscaler-client = {
      url = "github:Optiscaler-Client/Optiscaler-Client";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Otimizaçoes
    ksv-cachyos-settings-nixos = {
      url = "github:vivekanandan-ks/ksv-cachyos-settings-nixos";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
    };

    # Punktfunk (self-host)
    punktfunk = {
      url = "git+https://git.unom.io/unom/punktfunk?ref=nix-stable";
    };
  };

  perSystem =
    {
      pkgs,
      config,
      ...
    }:
    {
      # statix fica no devShell porque o caminho da config de lint no treefmt-nix
      # muda entre versões. Rodar sob demanda: `nix develop -c statix check .`
      treefmt = {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
        # Pega o que a revisão manual não pega: argumentos de função não usados.
        programs.deadnix.enable = true;
        settings.formatter.nixfmt.excludes = [
          "**/hardware-configuration.nix"
        ];
      };
      devShells.default =
        let
          pkgs' = pkgs.extend (
            _final: prev: {
              pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
                (_pyFinal: pyPrev: {
                  fastmcp-slim = pyPrev.fastmcp-slim.override {
                    mcp = pyPrev.mcp_1;
                  };
                })
              ];
            }
          );
        in
        pkgs'.mkShell {
          packages = with pkgs'; [
            nh
            nil
            nixfmt
            deadnix
            statix
            config.treefmt.build.wrapper
            mcp-nixos
          ];
        };
    };
}
