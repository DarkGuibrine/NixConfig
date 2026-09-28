{ ... }:
let
  common =
    {
      lib,
      pkgs,
      ...
    }:
    {
      nix = {
        package = pkgs.lixPackageSets.latest.lix;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-experimental-features = lib.mkDefault "flake-self-attrs";
          accept-flake-config = true;
          trusted-users = [
            "root"
            "@wheel"
          ];
          # 0/auto = detecta. Remover qualquer um dos dois regrESSIONa para 1
          # (builds serializados), porque esse é o default do Nix.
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
      programs.nix-ld.enable = true;
    };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}
