{
  mkNixosHost,
  ...
}:
{
  flake.nixosConfigurations.omega = mkNixosHost {
    system = "aarch64-linux";
    modules = [
      ./configuration.nix
    ];
  };
}
