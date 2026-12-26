{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { lib, ... }:
    let
      inherit (inventory) domain netbirdIps;
      catalog = import ./_catalog.nix { inherit domain netbirdIps; };
      defaultAlerts = [ { type = "ntfy"; } ];
      catalogEndpoints = map (s: {
        name = s.gatusName or s.title;
        group = s.gatusGroup or "Core Services";
        url = "https://${s.subdomain}.${domain}${s.healthPath or ""}";
        interval = "1m";
        conditions = s.gatusConditions;
        alerts = defaultAlerts;
      }) (lib.filter (s: s.inGatus or false) catalog);
    in
    {
      systemd.services.gatus = {
        after = [
          "traefik.service"
          "dns-server.service"
        ];
        unitConfig.OnFailure = "backup-failure-notify@%n.service";
      };

      services.gatus = {
        enable = true;
        settings = {
          metrics = true;
          web = {
            address = "127.0.0.1";
            port = 3001;
          };

          ui = {
            title = "Status | ${domain}";
            header = "Infraestrutura ${domain}";
            dark-mode = true;
          };

          alerting.ntfy = {
            url = "http://127.0.0.1:2586";
            topic = "infra-alerts";
            priority = 4;
            default-alert = {
              enabled = true;
              failure-threshold = 3;
              success-threshold = 2;
              send-on-resolved = true;
            };
          };

          endpoints = catalogEndpoints ++ [
            {
              name = "Forgejo (Git SSH :222)";
              group = "Core Services";
              url = "tcp://127.0.0.1:222";
              interval = "1m";
              conditions = [
                "[CONNECTED] == true"
              ];
              alerts = defaultAlerts;
            }
            {
              name = "Technitium DNS (Resolver)";
              group = "Rede & DNS";
              url = "172.30.0.53";
              interval = "1m";
              dns = {
                query-name = domain;
                query-type = "A";
              };
              conditions = [
                "[DNS_RCODE] == NOERROR"
              ];
              alerts = defaultAlerts;
            }
          ];
        };
      };
    };
}
