{
  description = "NixConfig - Desktop Alfa + VPS omega";
  inputs = {
    # Repositorios importantes/em uso
    nixpkgs.follows = "chaotic/nixpkgs";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    flake-parts.url = "github:hercules-ci/flake-parts";
    punktfunk.url = "git+https://git.unom.io/unom/punktfunk?ref=refs/tags/v0.39.0";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    millennium = {
      url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
    };
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcp-nixos.url = "github:utensils/mcp-nixos";
    ksv-cachyos-settings-nixos = {
       url = "github:vivekanandan-ks/ksv-cachyos-settings-nixos";
       inputs.nixpkgs.follows = "nixpkgs";
       inputs.treefmt-nix.follows = "treefmt-nix";
     };

    # Repositorios de intefaces / desativo quando nao estao sendo utilizadas
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel = {
      url = "git+https://github.com/noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-nixcord.follows = "nixpkgs";
    };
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
          inputs',
          system,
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
              inputs'.mcp-nixos.packages.default
            ];
          };
        };
    };
}
