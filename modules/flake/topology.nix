{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = lib.optional (inputs ? nix-topology) inputs.nix-topology.flakeModule;

  perSystem = lib.optionalAttrs (inputs ? nix-topology) {
    topology.modules = [
      {
        inherit (config.flake) nixosConfigurations;
      }
    ];
  };
}
