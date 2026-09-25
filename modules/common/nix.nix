{ ... }:
let
  common =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      nix = {
        package = pkgs.lixPackageSets.latest.lix;
        optimise.automatic = lib.mkDefault true;
        gc.automatic = lib.mkForce false;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-experimental-features = lib.mkDefault "flake-self-attrs";
          trusted-users = [
            "root"
            "@wheel"
          ];
          cores = lib.mkDefault 0;
          max-jobs = lib.mkDefault "auto";
        };
      };
      nixpkgs.config.allowUnfree = true;

      programs.nh = {
        enable = true;
        clean.enable = true;
        clean.extraArgs = "--keep-since 8d --keep 7";
        flake = "/etc/nixos";
      };
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [ ];
      };
    };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}
