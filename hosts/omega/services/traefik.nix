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
      defaultMiddlewares = [
        "rate-limit"
        "compress"
        "sec-headers"
      ];
      middlewaresFor =
        s:
        lib.optional (s.wt0Only or false) "wt0-only"
        ++ lib.optional (s.authRateLimit or false) "auth-rate-limit"
        ++ lib.optional (s.rateLimit or true) "rate-limit"
        ++ lib.optional (s.compress or true) "compress"
        ++ [ "sec-headers" ];
      catalogRouters = builtins.listToAttrs (
        map (
          s:
          lib.nameValuePair s.id {
            entryPoints = [ "websecure" ];
            rule = s.rule or "Host(`${s.subdomain}.${domain}`)";
            service = s.id;
            middlewares = middlewaresFor s;
            tls.certResolver = "letsencrypt";
            priority = 10;
          }
        ) catalog
      );
      catalogServices = builtins.listToAttrs (
        map (
          s:
          lib.nameValuePair s.id {
            loadBalancer = {
              servers = [ { url = s.backend; } ];
            }
            // lib.optionalAttrs (s ? serversTransport) {
              inherit (s) serversTransport;
            };
          }
        ) catalog
      );
    in
    {
      services = {
        traefik = {
          enable = true;
          staticConfigOptions = {
            log.level = "INFO";
            accessLog = {
              filePath = "/var/log/traefik/access.log";
              filters.statusCodes = [
                "400-499"
                "500-599"
              ];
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
              metrics.address = "127.0.0.1:8082";
            };
            metrics.prometheus = {
              entryPoint = "metrics";
              addEntryPointsLabels = true;
              addRoutersLabels = true;
              addServicesLabels = true;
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
                rule = "HostSNI(`*`) && !HostSNI(`netbird.${domain}`)";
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
              # Console do Punktfunk usa certificado autoassinado no backend `wt0`.
              serversTransports.punktfunk.insecureSkipVerify = true;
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
                doh-rate-limit.rateLimit = {
                  average = 500;
                  burst = 200;
                };
                compress.compress = { };
                oxicloud-canonical-redirect.redirectRegex = {
                  regex = "^https?://(webdav|dav)\\.${lib.escapeRegex domain}/(.*)";
                  replacement = "https://cloud.${domain}/\${2}";
                  permanent = false;
                };
                sec-headers.headers = {
                  stsSeconds = 31536000;
                  stsIncludeSubdomains = true;
                  contentTypeNosniff = true;
                  customFrameOptionsValue = "SAMEORIGIN";
                  permissionsPolicy = "camera=(), microphone=(), geolocation=()";
                  referrerPolicy = "strict-origin-when-cross-origin";
                };
              };
              routers = catalogRouters // {
                netbird-grpc = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`netbird.${domain}`) && (PathPrefix(`/signalexchange.SignalExchange/`) || PathPrefix(`/management.ManagementService/`) || PathPrefix(`/management.ProxyService/`))";
                  service = "netbird-server-h2c";
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
                netbird-backend = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`netbird.${domain}`) && (PathPrefix(`/relay`) || PathPrefix(`/ws-proxy/`) || PathPrefix(`/api`) || PathPrefix(`/oauth2`) || PathPrefix(`/.well-known/oauth-protected-resource/api/mcp`) || PathPrefix(`/.well-known/oauth-authorization-server/api/mcp/auth`) || PathPrefix(`/.well-known/openid-configuration/api/mcp/auth`))";
                  service = "netbird-server";
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
                technitium-doh = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`dns.${domain}`) && PathPrefix(`/dns-query`)";
                  service = "technitium-doh";
                  # Sem `compress` para preservar respostas binárias `application/dns-message` (RFC 8484).
                  middlewares = [
                    "wt0-only"
                    "doh-rate-limit"
                    "sec-headers"
                  ];
                  tls.certResolver = "letsencrypt";
                  priority = 100;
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
                forgejo-metrics = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`git.${domain}`) && PathPrefix(`/metrics`)";
                  service = "forgejo";
                  middlewares = [ "wt0-only" ] ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
                gatus-metrics = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`status.${domain}`) && PathPrefix(`/metrics`)";
                  service = "gatus";
                  middlewares = [ "wt0-only" ] ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
                miniflux-metrics = {
                  entryPoints = [ "websecure" ];
                  rule = "Host(`rss.${domain}`) && PathPrefix(`/metrics`)";
                  service = "miniflux";
                  middlewares = [ "wt0-only" ] ++ defaultMiddlewares;
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
                # Mantém endpoints DAV nos aliases legados e redireciona a UI web para
                # `OXICLOUD_BASE_URL` (evita mismatch de cookies/links/DPoP).
                oxicloud-legacy-web = {
                  entryPoints = [ "websecure" ];
                  rule = "(Host(`webdav.${domain}`) || Host(`dav.${domain}`)) && !(Path(`/webdav`) || PathPrefix(`/webdav/`) || Path(`/caldav`) || PathPrefix(`/caldav/`) || Path(`/carddav`) || PathPrefix(`/carddav/`) || Path(`/.well-known/caldav`) || PathPrefix(`/.well-known/caldav/`) || Path(`/.well-known/carddav`) || PathPrefix(`/.well-known/carddav/`) || Path(`/remote.php`) || PathPrefix(`/remote.php/`) || Path(`/ocs`) || PathPrefix(`/ocs/`) || Path(`/index.php`) || PathPrefix(`/index.php/`) || Path(`/status.php`) || Path(`/ready`) || Path(`/health`))";
                  service = "oxicloud";
                  middlewares = [
                    "oxicloud-canonical-redirect"
                    "sec-headers"
                  ];
                  tls.certResolver = "letsencrypt";
                  priority = 100;
                };
              };
              services = catalogServices // {
                netbird-server-h2c.loadBalancer.servers = [ { url = "h2c://172.30.0.2:80"; } ];
                netbird-server.loadBalancer.servers = [ { url = "http://172.30.0.2:80"; } ];
                technitium-doh.loadBalancer.servers = [ { url = "http://172.30.0.53:80"; } ];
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
        services.traefik = {
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          serviceConfig.ReadWritePaths = [
            "/var/lib/traefik"
            "/var/log/traefik"
          ];
        };
      };

      # Override `.local` (evita colisão com o `traefik-auth.conf` do próprio pacote fail2ban).
      # Lê apenas 401/429 (evita auto-ban por 403 do middleware wt0-only) e ignora 401 nos
      # prefixos DAV: clientes RFC sondam sem credencial antes de autenticar; força bruta
      # real atinge o limite do OxiCloud (30/min) e gera 429, que continua banido.
      environment.etc."fail2ban/filter.d/traefik-auth.local".text = ''
        [Definition]
        failregex = ^<HOST> - \S+ \[.*\] "[A-Z]+ .* HTTP/[^"]+" (401|429) \d+
        ignoreregex = ^\S+ - \S+ \[.*\] "[A-Z]+ /(webdav|caldav|carddav|remote\.php/(dav|webdav)|ocs|\.well-known/(caldav|carddav))([/?][^\s"]*)? HTTP/[^"]+" 401 \d+
      '';
    };
}
