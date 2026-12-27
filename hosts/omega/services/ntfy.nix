{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { pkgs, ... }:
    {
      services.ntfy-sh = {
        enable = true;
        settings = {
          base-url = "https://ntfy.${inventory.domain}";
          listen-http = "127.0.0.1:2586";
          behind-proxy = true;
          visitor-request-limit-exempt-hosts = "127.0.0.1,${inventory.netbirdIps.omega},${inventory.netbirdIps.alfa}";
          enable-metrics = true;
          metrics-listen-http = "127.0.0.1:9095";
        };
      };

      # Expõe o ntfy apenas no IP da malha NetBird (wt0) mantendo loopback 127.0.0.1:2586
      # para serviços locais e CI sem bind wildcard (0.0.0.0:2586).
      systemd = {
        sockets.ntfy-netbird = {
          description = "ntfy HTTP socket on NetBird (wt0)";
          wantedBy = [ "sockets.target" ];
          listenStreams = [ "${inventory.netbirdIps.omega}:2586" ];
          socketConfig.FreeBind = true;
        };

        services.ntfy-netbird = {
          description = "Proxy ntfy from NetBird (wt0) to loopback";
          requires = [
            "ntfy-netbird.socket"
            "ntfy-sh.service"
          ];
          after = [
            "ntfy-netbird.socket"
            "ntfy-sh.service"
          ];
          serviceConfig = {
            ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 127.0.0.1:2586";
            DynamicUser = true;
            PrivateTmp = true;
            NoNewPrivileges = true;
            ProtectSystem = "strict";
            ProtectHome = true;
          };
        };
      };

      # Acesso direto na malha NetBird (wt0) para envio de alertas do Alfa sem depender de DNS externo
      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 2586 ];
    };
}
