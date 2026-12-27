# Pacotes próprios: cada `pkgs/<nome>.nix` vira `pkgs.<nome>` (descoberta automática),
# exposto como `packages.<system>.<nome>` e no overlay usado pelos hosts.
{ inputs, lib, ... }:
let
  localPackages =
    pkgs:
    lib.packagesFromDirectoryRecursive {
      inherit (pkgs) callPackage;
      directory = ../../pkgs;
    };
in
{
  flake.overlays.default =
    final: prev:
    localPackages final
    // inputs.mcp-nixos.overlays.default final prev
    // {
      latencydevil = inputs.latencydevil.packages.${final.stdenv.hostPlatform.system}.default;
      optiscaler-client = inputs.optiscaler-client.packages.${final.stdenv.hostPlatform.system}.default;
    };

  perSystem =
    { pkgs, ... }:
    {
      packages = localPackages pkgs;
    };
}
