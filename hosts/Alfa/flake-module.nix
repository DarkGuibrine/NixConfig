{
  mkNixosHost,
  inputs,
  ...
}:
{
  flake.nixosConfigurations.Alfa = mkNixosHost {
    system = "x86_64-linux";
    modules = [
      ./configuration.nix
      inputs.home-manager.nixosModules.home-manager
    ];
  };
}
