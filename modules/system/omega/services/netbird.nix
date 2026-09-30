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

            # Vazia de proposito. Esta opcao nao tem default no nixpkgs
            # (e o modulo a acessa incondicionalmente), mas apontar para
            # https://${domain}/oauth2/... cria um deadlock de bootstrap: o
            # nginx roteia esse path de volta para 127.0.0.1:8011, ou seja, o
            # management tentando baixar a config OIDC de si mesmo ANTES de
            # subir. O nginx respondia 502 (backend fora do ar), o management
            # tratava como erro fatal e saia com status 1, cinco vezes, ate o
            # start-limit. O servico sobe se e somente se o IdP responder, e o
            # IdP sobe se e somente se o servico responder.
            #
            # Com string vazia o management nao tenta discovery nenhum: sobe e
            # roda as migrations normalmente, com ManagerType "none". O preco
            # e o login do dashboard, que precisa de um IdP real — ver
            # README.md -> Pendencias conhecidas.
            oidcConfigEndpoint = "";

            settings = {
              # SEM IdpManagerConfig aqui de proposito.
              # O `ManagerType` do schema antigo nao e mais aceito pelo
              # netbird 0.79: testei "netbird", "netbird-idp", "embedded",
              # "idp", "builtin" e todos devolvem `invalid manager type`.
              # O que ele aceita de verdade e "none"/"" e os IdP externos
              # (auth0, azure, keycloak, zitadel). Com "none" (default do
              # modulo) o management sobe e roda as migrations normalmente.
              #
              # Pendencia aberta: o stack antigo usava o IdP embutido
              # (issuer .../oauth2). Ver README.md -> Pendencias conhecidas.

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
      # vhost `netbird.darkgui.com.br` que o módulo já criou. Entre dois
      # prefixos o nginx escolhe o mais longo, MAS location regex ganha de
      # qualquer prefixo — por isso o fallback da SPA abaixo exclui os
      # prefixos de API no lookahead.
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
        # numa página interna. ATENÇÃO: location regex tem precedência sobre
        # prefixo no nginx, então o lookahead precisa excluir TUDO que é
        # API — inclusive `.well-known`, senão o discovery OIDC cai na SPA
        # (HTML 200) em vez de chegar ao management.
        "~ ^/(?!.well-known|api|oauth2|relay|ws-proxy/|signalexchange|management|nb-)" = {
          extraConfig = ''
            try_files $uri $uri.html $uri/ /index.html;
          '';
        };

        # Relay: /relay (HTTP+WS) e /ws-proxy/ (WebSocket) vão para o
        # relay local. O /relay também fala WebSocket — sem repassar
        # Upgrade/Connection o relay derruba com "Connection header does
        # not contain Upgrade".
        "/relay" = {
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
