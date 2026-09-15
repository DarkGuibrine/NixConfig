{
  mkNixosHost,
  ...
}:
{
  flake.nixosConfigurations.omega = mkNixosHost {
    system = "aarch64-linux";
    specialArgs = {
      vars = import ./vars.nix;
    };
    modules = [
      ./configuration.nix
    ];
  };
}
