{
  # Rota pública (`https://dav.<domínio>`) declarada em `services/traefik.nix`;
  # aqui fica apenas o servidor, escutando no loopback atrás do proxy.
  flake.modules.nixos.omega =
    {
      config,
      ...
    }:
    {
      # A senha vive em `secrets/omega.yaml` e chega ao processo via `{env}` do
      # hacdias/webdav; assim nada sensível vai para o /nix/store.
      sops = {
        secrets."webdav/password" = { };

        templates."webdav.env".content = ''
          WEBDAV_PASSWORD=${config.sops.placeholder."webdav/password"}
        '';
      };

      services.webdav = {
        enable = true;
        environmentFile = config.sops.templates."webdav.env".path;
        settings = {
          # Só escuta no loopback: o único caminho de entrada é o Traefik.
          # Porta 8093 porque 8090-8092 são beszel/glance/miniflux.
          address = "127.0.0.1";
          port = 8093;
          directory = "/srv/webdav";
          # `behindProxy` faz o log usar o IP real do cliente (última entrada
          # de X-Forwarded-For) em vez do endereço do Traefik.
          behindProxy = true;
          permissions = "CRUD";
          listing.enabled = true;
          log = {
            format = "json";
            outputs = [ "stderr" ];
          };
          users = [
            {
              username = "gui";
              password = "{env}WEBDAV_PASSWORD";
              permissions = "CRUD";
            }
          ];
        };
      };

      systemd = {
        tmpfiles.rules = [
          "d /srv/webdav 0750 webdav webdav -"
        ];

        # `ProtectSystem = strict` deixa o resto do FS somente leitura; apenas o
        # diretório servido permanece gravável.
        services.webdav.serviceConfig = {
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
          PrivateDevices = true;
          NoNewPrivileges = true;
          CapabilityBoundingSet = "";
          RestrictAddressFamilies = [
            "AF_INET"
            "AF_INET6"
          ];
          ReadWritePaths = [ "/srv/webdav" ];
        };
      };
    };
}
