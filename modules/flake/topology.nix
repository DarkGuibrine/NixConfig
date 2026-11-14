{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) inventory;
in
{
  imports = lib.optional (inputs ? nix-topology) inputs.nix-topology.flakeModule;

  perSystem = lib.optionalAttrs (inputs ? nix-topology) {
    topology.modules = [
      {
        inherit (config.flake) nixosConfigurations;

        # Rede overlay NetBird conectando Alfa e omega no diagrama
        networks.netbird = {
          name = "NetBird Mesh";
          cidrv4 = inventory.netbirdCidr;
        };

        nodes = {
          Alfa.interfaces.wt0 = {
            network = "netbird";
            addresses = [ inventory.netbirdIps.alfa ];
          };
          omega.interfaces.wt0 = {
            network = "netbird";
            addresses = [ inventory.netbirdIps.omega ];
          };
        };
      }
    ];
  };
}
