{
  description = "A very basic flake";
  inputs = {
    # Repositorios importantes/em uso
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable/";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-master.url = "github:nixos/nixpkgs";
    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko.url = "github:nix-community/disko";
    flake-parts.url = "github:hercules-ci/flake-parts";
    preload-ng.url = "github:miguel-b-p/preload-ng";
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    home-manager.url = "github:nix-community/home-manager/";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    nix-packages.url = "github:darkguibrine/nix-packages";
    kernel-thou.url = "github:thou-vow/linux-cachyos-lto-v3-nix";
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";
    millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
    proxmox-nixos.url = "github:SaumonNet/proxmox-nixos";
    nur.url = "github:nix-community/NUR";

    # Repositorios de intefaces / desativo quando nao estao sendo utilizadas
    #noctalia.url = "github:noctalia-dev/noctalia/cachix";
    #niri.url = "github:sodiboo/niri-flake";
    #mangowm.url = "github:mangowm/mango";
  };
  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      home-manager,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      flake = {
        nixosConfigurations = {
          # PC
          "Alfa" = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit inputs; };
            modules = [
              ./hosts/Alfa/configuration.nix
              ./mods/nixos/nixos.nix
            ];
          };
          # VPS
          "darkgui-vps" = nixpkgs.lib.nixosSystem {
            system = "aarch64-linux";
            specialArgs = { inherit inputs; };
            modules = [
              ./hosts/darkgui-vps/configuration.nix
              ./mods/nixos/nixos.nix
            ];
          };
        };
        # Home Manager
        homeConfigurations = {
          "gui@Alfa" = home-manager.lib.homeManagerConfiguration {
            pkgs = import nixpkgs {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };
            extraSpecialArgs = { inherit inputs; };
            modules = [
              ./hosts/Alfa/home.nix
              ./mods/home/home.nix
            ];
          };
        };
        systems = [
          "x86_64-linux"
          "aarch64-linux"
        ];
        perSystem =
          { config, pkgs, ... }:
          {

          };
      };
    };
}
