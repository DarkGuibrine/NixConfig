{
  hosts.omega.nixos =
    { inventory, ... }:
    let
      inherit (inventory) domain;
      httpsConditions = [
        "[STATUS] == 200"
        "[CERTIFICATE_EXPIRATION] > 168h"
      ];
      defaultAlerts = [ { type = "ntfy"; } ];
    in
    {
      services.gatus = {
        enable = true;
        settings = {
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

          endpoints = [
            {
              name = "Vaultwarden";
              group = "Core Services";
              url = "https://vault.${domain}/alive";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Forgejo (Web & API)";
              group = "Core Services";
              url = "https://git.${domain}/api/healthz";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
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
              name = "SearXNG";
              group = "Core Services";
              url = "https://searxng.${domain}/healthz";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "ntfy (Push Notifications)";
              group = "Core Services";
              url = "https://ntfy.${domain}/v1/health";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Beszel (Métricas)";
              group = "Core Services";
              url = "https://metrics.${domain}/api/health";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Glance (Dashboard)";
              group = "Core Services";
              url = "https://home.${domain}";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Miniflux (RSS)";
              group = "Core Services";
              url = "https://rss.${domain}/healthcheck";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Karakeep (Links)";
              group = "Core Services";
              url = "https://links.${domain}";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Pocket ID (SSO / Passkeys)";
              group = "Core Services";
              url = "https://auth.${domain}";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "NetBird Dashboard";
              group = "Rede & DNS";
              url = "https://netbird.${domain}";
              interval = "1m";
              conditions = httpsConditions;
              alerts = defaultAlerts;
            }
            {
              name = "Technitium DNS (Web)";
              group = "Rede & DNS";
              url = "https://dns.${domain}";
              interval = "1m";
              conditions = [
                "[STATUS] < 400"
                "[CERTIFICATE_EXPIRATION] > 168h"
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
