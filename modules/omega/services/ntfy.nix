{
  hosts.omega.nixos =
    { inventory, ... }:
    {
      # Servidor de notificações push ntfy-sh para alertas da infraestrutura
      services.ntfy-sh = {
        enable = true;
        settings = {
          base-url = "https://ntfy.${inventory.domain}";
          listen-http = "0.0.0.0:2586";
          behind-proxy = true;
          visitor-request-limit-exempt-hosts = "127.0.0.1,${inventory.netbirdIps.omega},${inventory.netbirdIps.alfa}";
        };
      };

      # Acesso direto na malha NetBird (wt0) para envio de alertas do Alfa/omega sem depender de DNS externo
      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 2586 ];
    };
}
