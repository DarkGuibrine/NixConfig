{
  hosts.omega.nixos =
    { inventory, ... }:
    let
      inherit (inventory) domain netbirdCidr;
      defaultMiddlewares = [
        "rate-limit"
        "compress"
        "sec-headers"
      ];
    in
    {
      services.traefik = {
        enable = true;
        staticConfigOptions = {
          log.level = "INFO";
          accesslog = true;
          entryPoints = {
            web = {
              address = ":80";
              http.redirections.entrypoint = {
                to = "websecure";
                scheme = "https";
              };
            };
            websecure = {
              address = ":443";
              allowACMEByPass = true;
              transport.respondingTimeouts = {
                readTimeout = 0;
                writeTimeout = 0;
                idleTimeout = 0;
              };
            };
          };
          certificatesResolvers.letsencrypt.acme = {
            email = "darkgui@protonmail.com";
            storage = "/var/lib/traefik/acme.json";
            tlsChallenge = true;
          };
          serversTransport.forwardingTimeouts = {
            responseHeaderTimeout = "0s";
            idleConnTimeout = "0s";
          };
        };
        dynamicConfigOptions = {
          tcp = {
            serversTransports.pp-v2.proxyProtocol.version = 2;
            routers.proxy-passthrough = {
              entryPoints = [ "websecure" ];
              rule = "HostSNI(`*`)";
              tls.passthrough = true;
              service = "proxy-tls";
              priority = 1;
            };
            services.proxy-tls.loadBalancer = {
              servers = [ { address = "172.30.0.5:8443"; } ];
              serversTransport = "pp-v2";
            };
          };
          http = {
            middlewares = {
              netbird-only.ipAllowList.sourceRange = [
                netbirdCidr
                "127.0.0.1/32"
                "::1/128"
                "172.30.0.0/24"
              ];
              rate-limit.rateLimit = {
                average = 100;
                burst = 50;
              };
              compress.compress = { };
              sec-headers.headers = {
                stsSeconds = 31536000;
                stsIncludeSubdomains = true;
                contentTypeNosniff = true;
                referrerPolicy = "strict-origin-when-cross-origin";
              };
            };
            routers = {
              netbird-grpc = {
                entryPoints = [ "websecure" ];
                rule = "Host(`netbird.${domain}`) && (PathPrefix(`/signalexchange.SignalExchange/`) || PathPrefix(`/management.ManagementService/`) || PathPrefix(`/management.ProxyService/`))";
                service = "netbird-server-h2c";
                tls.certResolver = "letsencrypt";
                priority = 100;
              };
              netbird-backend = {
                entryPoints = [ "websecure" ];
                rule = "Host(`netbird.${domain}`) && (PathPrefix(`/relay`) || PathPrefix(`/ws-proxy/`) || PathPrefix(`/api`) || PathPrefix(`/oauth2`))";
                service = "netbird-server";
                tls.certResolver = "letsencrypt";
                priority = 100;
              };
              netbird-dashboard = {
                entryPoints = [ "websecure" ];
                rule = "Host(`netbird.${domain}`)";
                service = "netbird-dashboard";
                middlewares = defaultMiddlewares;
                tls.certResolver = "letsencrypt";
                priority = 10;
              };
              technitium = {
                entryPoints = [ "websecure" ];
                rule = "Host(`dns.${domain}`)";
                service = "technitium";
                middlewares = defaultMiddlewares;
                tls.certResolver = "letsencrypt";
                priority = 10;
              };
              vaultwarden = {
                entryPoints = [ "websecure" ];
                rule = "Host(`vault.${domain}`)";
                service = "vaultwarden";
                middlewares = defaultMiddlewares;
                tls.certResolver = "letsencrypt";
                priority = 10;
              };
              searxng = {
                entryPoints = [ "websecure" ];
                rule = "Host(`searxng.${domain}`)";
                service = "searxng";
                middlewares = defaultMiddlewares;
                tls.certResolver = "letsencrypt";
                priority = 10;
              };
              forgejo = {
                entryPoints = [ "websecure" ];
                rule = "Host(`git.${domain}`)";
                service = "forgejo";
                middlewares = defaultMiddlewares;
                tls.certResolver = "letsencrypt";
                priority = 10;
              };
              gatus = {
                entryPoints = [ "websecure" ];
                rule = "Host(`status.${domain}`)";
                service = "gatus";
                middlewares = defaultMiddlewares;
                tls.certResolver = "letsencrypt";
                priority = 10;
              };
            };
            services = {
              netbird-server-h2c.loadBalancer.servers = [ { url = "h2c://172.30.0.2:80"; } ];
              netbird-server.loadBalancer.servers = [ { url = "http://172.30.0.2:80"; } ];
              netbird-dashboard.loadBalancer.servers = [ { url = "http://172.30.0.3:80"; } ];
              technitium.loadBalancer.servers = [ { url = "http://172.30.0.53:5380"; } ];
              vaultwarden.loadBalancer.servers = [ { url = "http://127.0.0.1:8080"; } ];
              searxng.loadBalancer.servers = [ { url = "http://127.0.0.1:8888"; } ];
              forgejo.loadBalancer.servers = [ { url = "http://127.0.0.1:3000"; } ];
              gatus.loadBalancer.servers = [ { url = "http://127.0.0.1:3001"; } ];
            };
          };
        };
      };
    };
}
