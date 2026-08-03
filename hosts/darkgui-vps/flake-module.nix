{
  mkNixosHost,
  ...
}:
{
  flake.nixosConfigurations.darkgui-vps = mkNixosHost {
    system = "aarch64-linux";
    modules = [
      ./configuration.nix
    ];
  };
}
