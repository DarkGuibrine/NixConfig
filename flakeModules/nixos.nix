# Helper mkNixosHost: fabrica nixosSystem com inputs injetados por padrao.
# Evita repetir specialArgs em cada host; extras entram via specialArgs opcional.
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
      modules = modules;
    };
}
