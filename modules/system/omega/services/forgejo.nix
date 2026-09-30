# Forgejo nativo (substitui o container `forgejo` + `forgejo-db` MySQL).
#
# BANCO DE DADOS: o compose rodava MySQL 8 num container. Aqui roda PostgreSQL
# nativo — que é o que a comunidade Forgejo/Gitea usa, evita um daemon a mais
# e integra com o backup do sistema. Isso QUEBRA a compatibilidade do banco:
# a migração é dump do MySQL -> restore no Postgres (comandos no README.md),
# não é só copiar o diretório de dados.
#
# A configuração vai em app.ini declarado (useWizard = false). O app.ini que
# hoje vive no volume `./forgejo/conf/app.ini` é sobrescrito — o que é o
# objetivo, mas vale conferir as chaves antes do primeiro boot.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf mkMerge;
  cfg = config.selfHost;
  secrets = n: "${cfg.secretsDir}/${n}";
  domain = "git.darkgui.com.br";
in
{
  config.hosts.omega.nixos = mkMerge [
    (mkIf cfg.enable.forgejo {
      services.postgresql = {
        enable = true;
        ensureDatabases = [ "forgejo" ];
      };

      services.forgejo = {
        enable = true;
        useWizard = false;

        # Habilita o suporte a git-lfs do módulo: sem isto o
        # `secrets.server.LFS_JWT_SECRET` não é ligado e o binário tenta
        # gerar+salvar o segredo no app.ini (read-only) e morre em loop com
        # "permission denied". O módulo também define LFS_START_SERVER
        # sozinho quando isto está ligado.
        lfs.enable = true;

        database = {
          type = "postgres";
          host = "127.0.0.1";
          port = 5432;
          name = "forgejo";
          user = "forgejo";
          createDatabase = true;
          passwordFile = secrets "forgejo-db.pass";
        };

        # O módulo só escreve `[oauth2] JWT_SECRET`, mas o Forgejo 15 lê
        # `[security] JWT_SECRET`. Sem isto ele tenta gerar um e gravar no
        # app.ini — que o módulo deixa read-only de propósito (`chmod u-w`) —
        # e morre com permission denied. Apontamos para o mesmo arquivo que
        # a migração copiou, preservando os tokens já emitidos.
        # Caminho do stateDir padrao do modulo (/var/lib/forgejo) — NAO e
        # ${selfHost.dataDir}/forgejo, que seria /var/lib/omega/forgejo e
        # nao existe (da "No such file or directory" no passo CREDENTIALS).
        secrets.security.JWT_SECRET = "/var/lib/forgejo/custom/conf/oauth2_jwt_secret";

        settings = {
          server = {
            DOMAIN = domain;
            ROOT_URL = "https://${domain}/";
            # Só o nginx (local) fala com o Forgejo.
            HTTP_ADDR = "127.0.0.1";
            HTTP_PORT = 3000;
            SSH_DOMAIN = domain;
            SSH_PORT = 222;
            SSH_LISTEN_PORT = 222;
            # LFS_START_SERVER vem do `lfs.enable = true` acima (o módulo
            # define sozinho); não repetir aqui.
          };

          # Mantém o comportamento atual: o compose não desligava o registro,
          # então o forge é público. Se preferir fechado:
          #   service.DISABLE_REGISTRATION = true;
          service.ENABLE_NOTIFY_MAIL = false;
        };

      # O módulo gera sozinho SECRET_KEY / INTERNAL_TOKEN / JWT_SECRET /
      # LFS_JWT_SECRET em <customDir>/conf quando os arquivos não existem.
      # Copie o `conf/` do container antigo para lá antes do primeiro boot,
      # senão os tokens já emitidos (LFS, OAuth2) deixam de valer.
      };

      # O Forgejo escuta 222 para SSH (git por SSH), como no compose.
      networking.firewall.allowedTCPPorts = [ 222 ];
    })

    (mkIf cfg.enable.forgejoRunner {
      # O compose rodava `docker:dind` privilegiado só para dar runtime de
      # container ao runner. Aqui o runner usa o próprio docker do host:
      # menos um container privilegiado e sem dockerd aninhado.
      services.forgejo-runner.instances.default = {
        enable = true;

        settings = {
          runner = {
            capacity = 1;
            timeout = "3h";
            shutdown_timeout = "3h";
            fetch_timeout = "30s";
            fetch_interval = "2s";
            report_interval = "1s";
            labels = [ "docker:docker://node:20-bookworm" ];
          };
          cache = {
            enabled = true;
          };
          log = {
            level = "info";
            job_level = "info";
          };
        };

        # `settings` leva url e uuid; só o token vai por `secrets`, que tem a
        # mesma estrutura mas com paths no lugar dos valores.
        settings.server.connections.forgejo = {
          url = "https://${domain}/";
          uuid = "efb8e2b3-a6c2-45c2-9faf-eff4137f4ebb";
        };

        # `token_url`, e nao `token`. O runner 13.2.0 so entende o valor na
        # forma `token_url: file:$CREDENTIALS_DIRECTORY/...`; com `token` o
        # modulo gera `token: file:...` e o runner trata a string LITERAL
        # "file:$CREDENTIALS_DIRECTORY/server__connections__forgejo__token"
        # como se fosse o token, daí:
        #   invalid `server` settings: connection "forgejo" is invalid:
        #   token contains invalid characters
        # (o binario nao tem nenhuma referencia a CREDENTIALS_DIRECTORY, o
        # que confirma que ele nunca expande esse prefixo).
        secrets.server.connections.forgejo.token_url = secrets "forgejo-runner.token";
      };
    })
  ];
}
