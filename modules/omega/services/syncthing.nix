{
  hosts.omega.nixos =
    { inventory, ... }:
    {
      # Sincronização P2P com o Alfa restrita à malha NetBird (wt0)
      services.syncthing = {
        enable = true;
        guiAddress = "${inventory.netbirdIps.omega}:8384";
        dataDir = "/var/lib/syncthing";
        overrideDevices = false;
        overrideFolders = false;
      };

      networking.firewall.interfaces.wt0 = {
        allowedTCPPorts = [
          8384
          22000
        ];
        allowedUDPPorts = [
          21027
          22000
        ];
      };
    };
}
