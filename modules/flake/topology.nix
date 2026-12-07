{
  config,
  inputs,
  ...
}:
let
  inherit (config) inventory;
in
{
  imports = [ inputs.nix-topology.flakeModule ];

  perSystem = {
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
