{ inputs, ... }:
{
  _file = ./nixos.nix;

  _module.args.mkNixosHost =
    {
      system,
      modules,
      specialArgs ? { },
    }:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit inputs;
      }
      // specialArgs;
      modules = [
        ../mods/nixos/nixos.nix
      ]
      ++ modules;
    };
}
