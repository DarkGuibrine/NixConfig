# Base do Nix: Lix, flakes, otimização, nh e nix-ld.
# Lix é o fork comunitário do Nix; nh centraliza switch/clean.
{ config, lib, pkgs, ... }:
{
  nix = {
    # Lix: implementação alternativa do Nix, compatível com flakes.
    package = pkgs.lixPackageSets.latest.lix;
    optimise.automatic = lib.mkDefault true;
    gc.automatic = lib.mkForce false; # nh clean já faz isso (evita conflito)
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      extra-experimental-features = lib.mkDefault "flake-self-attrs";
      trusted-users = [ "root" "@wheel" ];
      cores = lib.mkDefault 0; # 0 = usa todos os núcleos no build.
      max-jobs = lib.mkDefault "auto";
    };
  };
  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 8d --keep 7"; # Retenção: 7 gerações ou 8 dias.
    flake = "/etc/nixos"; # Flake padrão p/ `nh os switch` sem -f.
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ ];
  };
}
