{
  hosts.omega.nixos = {
    # Servidor Atuin para sincronização criptografada de histórico do shell na malha NetBird (wt0)
    services.atuin = {
      enable = true;
      host = "0.0.0.0";
      port = 8889;
      openRegistration = true;
      database.createLocally = true;
    };

    networking.firewall.interfaces.wt0.allowedTCPPorts = [ 8889 ];
  };
}
