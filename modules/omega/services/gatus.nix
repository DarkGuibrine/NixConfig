{
  hosts.omega.nixos =
    { inventory, ... }:
    let
      inherit (inventory) domain;
      httpsConditions = [
        "[STATUS] == 200"
        "[CERTIFICATE_EXPIRATION] > 168h"
      ];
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

          endpoints = [
            {
              name = "Vaultwarden";
              group = "Core Services";
              url = "https://vault.${domain}/alive";
              interval = "1m";
              conditions = httpsConditions;
            }
            {
              name = "Forgejo (Web & API)";
              group = "Core Services";
              url = "https://git.${domain}/api/healthz";
              interval = "1m";
              conditions = httpsConditions;
            }
            {
              name = "Forgejo (Git SSH :222)";
              group = "Core Services";
              url = "tcp://127.0.0.1:222";
              interval = "1m";
              conditions = [
                "[CONNECTED] == true"
              ];
            }
            {
              name = "SearXNG";
              group = "Core Services";
              url = "https://searxng.${domain}/healthz";
              interval = "1m";
              conditions = httpsConditions;
            }
            {
              name = "NetBird Dashboard";
              group = "Rede & DNS";
              url = "https://netbird.${domain}";
              interval = "1m";
              conditions = httpsConditions;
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
            }
          ];
        };
      };
    };
}
