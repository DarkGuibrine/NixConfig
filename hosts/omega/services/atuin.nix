{
  hosts.omega.nixos =
    { inventory, ... }:
    {
      # Servidor Atuin para sincronização criptografada de histórico do shell restrito à malha NetBird (wt0)
      services.atuin = {
        enable = true;
        host = inventory.netbirdIps.omega;
        port = 8889;
        openRegistration = false;
        database.createLocally = true;
      };

      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 8889 ];
    };
}
