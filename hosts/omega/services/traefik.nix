{
  hosts.omega.nixos =
    {
      config,
      inventory,
      ...
    }:
    let
      inherit (inventory) domain;
      defaultMiddlewares = [
        "rate-limit"
        "compress"
        "sec-headers"
      ];
      # A rota do Suwayomi só vira pública quando o secret de basic auth foi declarado.
      hasSuwayomiAuth = config.sops.secrets ? "suwayomi/admin_password";
    in
    {
      services = {
        traefik = {
          enable = true;
          staticConfigOptions = {
            log.level = "INFO";
            accessLog = {
              filePath = "/var/log/traefik/access.log";
              filters.statusCodes = [ "400-499" ];
            };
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
                  idleTimeout = "180s";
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
              idleConnTimeout = "180s";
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
            tls.options.default = {
              minVersion = "VersionTLS12";
              sniStrict = true;
              cipherSuites = [
                "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256"
                "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256"
                "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"
                "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384"
                "TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256"
                "TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256"
              ];
            };
            http = {
              middlewares = {
                wt0-only.ipAllowList.sourceRange = [
                  "127.0.0.0/8"
                  "::1/128"
                  "172.30.0.0/24"
                  "fc00::/7"
                  "fe80::/10"
                  inventory.netbirdCidr
                ];
                auth-rate-limit.rateLimit = {
                  average = 15;
                  burst = 30;
                };
                rate-limit.rateLimit = {
                  average = 100;
                  burst = 50;
                };
                compress.compress = { };
                sec-headers.headers = {
                  stsSeconds = 31536000;
                  stsIncludeSubdomains = true;
                  contentTypeNosniff = true;
                  customFrameOptionsValue = "SAMEORIGIN";
                  permissionsPolicy = "camera=(), microphone=(), geolocation=()";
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
                technitium-doh = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`dns.${domain}`) && PathPrefix(`/dns-query`)";
                  service = "technitium-doh";
                  # Sem `compress` para preservar respostas binárias `application/dns-message` (RFC 8484).
                  middlewares = [
                    "wt0-only"
                    "rate-limit"
                    "sec-headers"
                  ];
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
                technitium = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`dns.${domain}`)";
                  service = "technitium";
                  middlewares = [
                    "wt0-only"
                    "auth-rate-limit"
                  ]
                  ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                vaultwarden-admin = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`vault.${domain}`) && PathPrefix(`/admin`)";
                  service = "vaultwarden";
                  middlewares = [
                    "wt0-only"
                    "auth-rate-limit"
                  ]
                  ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 100;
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
                  middlewares = [ "wt0-only" ] ++ defaultMiddlewares;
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
                ntfy = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`ntfy.${domain}`)";
                  service = "ntfy";
                  middlewares = [ "wt0-only" ] ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                beszel = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`metrics.${domain}`)";
                  service = "beszel";
                  middlewares = [ "wt0-only" ] ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                glance = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`home.${domain}`)";
                  service = "glance";
                  middlewares = defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                miniflux = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`rss.${domain}`)";
                  service = "miniflux";
                  middlewares = defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                karakeep = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`links.${domain}`)";
                  service = "karakeep";
                  middlewares = defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                immich = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`photos.${domain}`)";
                  service = "immich";
                  middlewares = defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
                suwayomi = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`manga.${domain}`)";
                  service = "suwayomi";
                  # Sem basic auth configurado o acesso fica restrito à malha `wt0`.
                  middlewares =
                    (if hasSuwayomiAuth then [ "auth-rate-limit" ] else [ "wt0-only" ]) ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 10;
                };
              };
              services = {
                netbird-server-h2c.loadBalancer.servers = [ { url = "h2c://172.30.0.2:80"; } ];
                netbird-server.loadBalancer.servers = [ { url = "http://172.30.0.2:80"; } ];
                netbird-dashboard.loadBalancer.servers = [ { url = "http://172.30.0.3:80"; } ];
                technitium-doh.loadBalancer.servers = [ { url = "http://172.30.0.53:80"; } ];
                technitium.loadBalancer.servers = [ { url = "http://172.30.0.53:5380"; } ];
                vaultwarden.loadBalancer.servers = [ { url = "http://127.0.0.1:8080"; } ];
                searxng.loadBalancer.servers = [ { url = "http://127.0.0.1:8888"; } ];
                forgejo.loadBalancer.servers = [ { url = "http://127.0.0.1:3000"; } ];
                gatus.loadBalancer.servers = [ { url = "http://127.0.0.1:3001"; } ];
                ntfy.loadBalancer.servers = [ { url = "http://127.0.0.1:2586"; } ];
                beszel.loadBalancer.servers = [ { url = "http://127.0.0.1:8090"; } ];
                glance.loadBalancer.servers = [ { url = "http://127.0.0.1:8091"; } ];
                miniflux.loadBalancer.servers = [ { url = "http://127.0.0.1:8092"; } ];
                karakeep.loadBalancer.servers = [ { url = "http://127.0.0.1:3002"; } ];
                immich.loadBalancer.servers = [ { url = "http://${inventory.netbirdIps.alfa}:2283"; } ];
                suwayomi.loadBalancer.servers = [ { url = "http://127.0.0.1:8093"; } ];
              };
            };
          };
        };

        logrotate = {
          enable = true;
          settings.traefik = {
            files = "/var/log/traefik/access.log";
            frequency = "daily";
            rotate = 14;
            compress = true;
            delaycompress = true;
            missingok = true;
            notifempty = true;
            copytruncate = true;
            su = "traefik adm";
          };
        };

        fail2ban.jails.traefik-auth.settings = {
          enabled = true;
          filter = "traefik-auth";
          port = "http,https";
          logpath = "/var/log/traefik/access.log";
          backend = "auto";
          findtime = 600;
          bantime = 3600;
          maxretry = 15;
        };
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/log/traefik 0750 traefik adm -"
          "f /var/log/traefik/access.log 0640 traefik adm -"
        ];
        services.traefik.serviceConfig.ReadWritePaths = [
          "/var/lib/traefik"
          "/var/log/traefik"
        ];
      };

      # Jail HTTP no Fail2ban lendo erros 401/403/429 do accessLog do Traefik
      environment.etc."fail2ban/filter.d/traefik-auth.conf".text = ''
        [Definition]
        failregex = ^<HOST> - \S+ \[.*\] "[A-Z]+ .* HTTP/[^"]+" (401|403|429) \d+
        ignoreregex =
      '';
    };
}
