{
  description = "NixConfig - Desktop Alfa + VPS omega";
  inputs = {
    # Repositorios importantes/em uso
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    chaotic.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    hermes-agent.inputs.nixpkgs.follows = "nixpkgs";
    millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    treefmt-nix.url = "github:numtide/treefmt-nix";

    # Repositorios de intefaces / desativo quando nao estao sendo utilizadas
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    umbriel.url = "git+https://github.com/noctalia-dev/umbriel";
    #niri.url = "git+https://codeberg.org/BANanaD3V/niri-nix";
    #mangowm.url = "github:mangowm/mango";
    #singularity-desktop.url = "github:mateoalfaro/singularity-flake";
  };
  outputs =
    inputs@{
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      imports = [
        ./flakeModules/nixos.nix
        ./hosts/Alfa/flake-module.nix
        ./hosts/omega/flake-module.nix
        inputs.treefmt-nix.flakeModule
      ];

      perSystem =
        {
          pkgs,
          config,
          ...
        }:
        {
          treefmt = {
            projectRootFile = "flake.nix";
            programs.nixfmt.enable = true;
            settings.formatter.nixfmt.excludes = [
              # Auto-gerado pelo nixos-generate-config, não deve ser formatado
              "**/hardware-configuration.nix"
            ];
          };
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              nh
              git-crypt
              nil
              nixfmt
              config.treefmt.build.wrapper
            ];
          };
        };
    };
}
