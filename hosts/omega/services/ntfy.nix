{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega = _: {
    services.ntfy-sh = {
      enable = true;
      settings = {
        base-url = "https://ntfy.${inventory.domain}";
        listen-http = "0.0.0.0:2586";
        behind-proxy = true;
        visitor-request-limit-exempt-hosts = "127.0.0.1,${inventory.netbirdIps.omega},${inventory.netbirdIps.alfa}";
        enable-metrics = true;
        metrics-listen-http = "127.0.0.1:9095";
      };
    };

    # Acesso direto na malha NetBird (wt0) para envio de alertas do Alfa/omega sem depender de DNS externo
    networking.firewall.interfaces.wt0.allowedTCPPorts = [ 2586 ];
  };
}
