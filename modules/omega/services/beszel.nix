{
  hosts.omega.nixos =
    { inventory, ... }:
    {
      # Hub de observabilidade Beszel + agente local do omega
      services.beszel = {
        hub = {
          enable = true;
          host = "127.0.0.1";
          port = 8090;
        };

        agent = {
          enable = true;
          smartmon.enable = true;
          environment = {
            LISTEN = "127.0.0.1:45876";
            KEY = inventory.sshKeys.admin;
            SKIP_GPU = true;
          };
        };
      };
    };
}
