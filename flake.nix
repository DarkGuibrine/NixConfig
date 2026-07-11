{
  description = "A very basic flake";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable/";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-master.url = "github:nixos/nixpkgs";
    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";
    flake-parts.url = "github:hercules-ci/flake-parts";
    preload-ng.url = "github:miguel-b-p/preload-ng";
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    disko.url = "github:nix-community/disko";
    home-manager.url = "github:nix-community/home-manager/";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    my-pkgs.url = "git+https://git.darkgui.com.br/DarkGui/nix-pkgs";
    thou-pkgs.url = "github:thou-vow/nix-packages";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    niri.url = "github:sodiboo/niri-flake";
    millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
    proxmox-nixos.url = "github:SaumonNet/proxmox-nixos";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    sops-nix.url = "github:Mic92/sops-nix";
    mangowm.url = "github:mangowm/mango";
    nur.url = "github:nix-community/NUR";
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
