# NetBird self-hosted: management + signal + dashboard + relay, tudo nativo.
#
# Substitui o stack de 5 containers (netbird-server, netbird-dashboard,
# netbird-proxy, netbird-traefik, dns-server) por módulos NixOS + nginx.
#
# O que o módulo do nixpkgs já faz sozinho (enableNginx = true):
#   /api                             -> management (REST)
#   /management.ManagementService/   -> management (gRPC)
#   /signalexchange.SignalExchange/  -> signal (gRPC)
#   /                               -> dashboard (SPA estática)
#
# O que falta e está logo abaixo: as rotas do IdP OAuth2 embutido e as do
# relay, que o módulo não conhece.
#
# POR QUE O RELAY NÃO FAZ TLS PRÓPRIO
# O 443 já é do nginx, e dois clientes ACME para o mesmo nome não convivem.
# Então o relay escuta HTTP cru em 127.0.0.1:8443 e o nginx termina TLS e
# repassa X-Real-IP / X-Real-Port — daí o `trusted-proxies`.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf mkMerge;

  cfg = config.selfHost;
  domain = "netbird.darkgui.com.br";

  secrets = n: "${cfg.secretsDir}/${n}";
in
{
  config.hosts.omega.nixos = mkMerge [
    (mkIf cfg.enable.netbird {
      services.netbird = {
        server = {
          enable = true;
          inherit domain;
          # O nginx deste módulo é o mesmo que serve o resto do site.
          enableNginx = true;

          management = {
            port = 8011;
            metricsPort = 9090;
            dnsDomain = "netbird.selfhosted";
            # O TURN é o STUN embutido no relay (mesma máquina, 127.0.0.1).
            turnDomain = domain;
            turnPort = 3478;
            oidcConfigEndpoint = "https://${domain}/oauth2/.well-known/openid-configuration";

            settings = {
              # IdP embutido do próprio NetBird (o compose usava o mesmo:
              # issuer .../oauth2, sem Auth0/Azure/Keycloak).
              IdpManagerConfig = {
                ManagerType = "netbird";
                ClientConfig = {
                  Issuer = "https://${domain}/oauth2";
                  TokenEndpoint = "https://${domain}/oauth2/token";
                  ClientID = "netbird";
                  ClientSecret = "";
                  GrantType = "authorization_code";
                };
              };

              PKCEAuthorizationFlow.ProviderConfig = {
                Audience = "netbird";
                ClientID = "netbird";
                AuthorizationEndpoint = "https://${domain}/oauth2/auth";
                TokenEndpoint = "https://${domain}/oauth2/token";
                Scope = "openid profile email offline_access api";
                RedirectURLs = [ "http://localhost:53000" ];
              };

              DeviceAuthorizationFlow = {
                Provider = "netbird";
                ProviderConfig = {
                  Audience = "netbird";
                  ClientID = "netbird";
                  TokenEndpoint = "https://${domain}/oauth2/token";
                  DeviceAuthEndpoint = "https://${domain}/oauth2/device-auth";
                  Scope = "openid profile email offline_access api";
                };
              };

              TURNConfig = {
                # Sem servidor TURN dedicado: o STUN embutido do relay cobre
                # a descoberta; turnos com senha exigiriam um coturn à parte.
                Turns = [ ];
                Secret = { _secret = secrets "netbird-turn.secret"; };
                TimeBasedCredentials = false;
              };

              Signal = {
                Proto = "https";
                URI = "${domain}:443";
                Username = "";
                Password = null;
              };

              Stuns = [
                {
                  Proto = "udp";
                  URI = "stun:${domain}:3478";
                  Username = "";
                  Password = null;
                }
              ];

              # O proxy TLS é o nginx, no próprio host.
              ReverseProxy = {
                TrustedHTTPProxies = [ "127.0.0.1/32" ];
                TrustedHTTPProxiesCount = 1;
                TrustedPeers = [ "0.0.0.0/0" ];
              };

              StoreConfig.Engine = "sqlite";

              # Tem que ser EXATAMENTE a chave que criptografa o store.db
              # que veio do container — copiar o banco sem essa chave deixa
              # os dados ilegíveis. Ver README.md.
              DataStoreEncryptionKey = {
                _secret = secrets "netbird-datastore.key";
              };
            };
          };

          signal.port = 8012;

          dashboard = {
            enable = true;
            settings = {
              # IdP embutido: authority = .../oauth2, redirect URI volta para
              # o próprio dashboard (é o /nb-auth que cai no try_files).
              AUTH_AUTHORITY = "https://${domain}/oauth2";
              AUTH_CLIENT_ID = "netbird";
              AUTH_CLIENT_SECRET = "";
              AUTH_AUDIENCE = "netbird";
              AUTH_SUPPORTED_SCOPES = "openid profile email offline_access api";
              AUTH_REDIRECT_URI = "https://${domain}/nb-auth";
              AUTH_SILENT_REDIRECT_URI = "https://${domain}/nb-silent-auth";
              USE_AUTH0 = false;
            };
          };
        };

        relay = {
          enable = true;
          authSecretFile = secrets "netbird-auth.secret";

          settings = {
            # HTTP cru; o nginx termina TLS e injeta X-Real-IP/X-Real-Port.
            # 8444 e não 8443 porque o code-server usa 8443 (code-server.nix).
            listen-address = "127.0.0.1:8444";
            exposed-address = "rels://${domain}:443";
            trusted-proxies = "127.0.0.1";

            enable-stun = true;
            stun-ports = [ 3478 ];

            log-level = "info";
            metrics-port = 9092;
            health-listen-address = "127.0.0.1:9000";
          };
        };
      };

      # Rotas que o módulo do NetBird não gera sozinho. Todas entram no mesmo
      # vhost `netbird.darkgui.com.br` que o módulo já criou — o nginx escolhe
      # pelo prefixo mais longo, então /api continua ganhando de /.
      services.nginx.virtualHosts.${domain} = {
        enableACME = true;
        forceSSL = true;

        locations = {
        # IdP OAuth2 embutido: os clientes (CLI, dashboard, peers) descobrem e
        # autenticam por aqui. Sem estas locations o login não funciona.
        "/oauth2" = {
          proxyPass = "http://127.0.0.1:8011";
          extraConfig = ''
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
          '';
        };

        "/.well-known/openid-configuration" = {
          proxyPass = "http://127.0.0.1:8011";
          extraConfig = ''
            proxy_set_header Host $host;
            proxy_set_header X-Forwarded-Proto $scheme;
          '';
        };

        # Callbacks do dashboard: são rotas da SPA, não arquivos. Sem o
        # try_files caem no 404 do dashboard e o login não volta pro app.
        "/nb-auth" = {
          extraConfig = ''
            try_files $uri $uri/ /index.html;
          '';
        };

        "/nb-silent-auth" = {
          extraConfig = ''
            try_files $uri $uri/ /index.html;
          '';
        };

        # Dashboard SPA com history routing: rotas como /peers, /network,
        # /login não existem como arquivo. O módulo do NetBird só faz
        # try_files ... =404, então sem isto o dashboard quebra ao dar F5
        # numa página interna. O lookahead deixa de fora tudo que é API
        # (esses prefixes são locattions próprias, e regex tem precedência
        # sobre prefixo no nginx).
        "~ ^/(?!api|oauth2|relay|ws-proxy/|signalexchange|management|nb-)" = {
          extraConfig = ''
            try_files $uri $uri.html $uri/ /index.html;
          '';
        };

        # Relay: /relay (HTTP) e /ws-proxy/ (WebSocket) vão para o relay local.
        "/relay" = {
          proxyPass = "http://127.0.0.1:8444";
          extraConfig = ''
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_set_header X-Real-Port $server_port;
            proxy_http_version 1.1;
            proxy_buffering off;
            proxy_read_timeout 1d;
            proxy_send_timeout 1d;
          '';
        };

        "/ws-proxy/" = {
          proxyPass = "http://127.0.0.1:8444";
          extraConfig = ''
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_set_header X-Real-Port $server_port;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
            proxy_buffering off;
            proxy_read_timeout 1d;
            proxy_send_timeout 1d;
          '';
        };
        };
      };

      networking.firewall.allowedUDPPorts = [ 3478 ];
    })
  ];
}
