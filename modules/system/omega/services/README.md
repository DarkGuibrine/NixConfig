# Self-hosted no Nix — omega

Porta dos `docker-compose.yml` de `/home/nixos/self-host` para a configuração
declarativa do omega. A pasta é importada automaticamente pelo `import-tree`
(veja `modules/flake-file.nix` na raiz), então cada arquivo aqui já entra no
flake sem registro em lugar nenhum.

## Como cada serviço ficou

| Serviço | Antes | Agora | Onde |
| --- | --- | --- | --- |
| Reverse proxy / TLS | container `netbird-traefik` | `services.nginx` + ACME nativo | `nginx.nix` |
| DNS | container `dns-server` (Technitium) | `services.technitium-dns-server` | `technitium.nix` |
| NetBird server | 5 containers (server, dashboard, proxy, traefik, dns) | `services.netbird.{server,relay}` | `netbird.nix` |
| NetBird exit node | container cliente dentro do gluetun | igual, mas container Nix | `gluetun.nix` |
| Gluetun + webui | containers | containers Nix | `gluetun.nix` |
| Forgejo | containers + MySQL | `services.forgejo` + PostgreSQL | `forgejo.nix` |
| Forgejo Actions | `docker:dind` + runner | `services.forgejo-runner` no docker do host | `forgejo.nix` |
| Vaultwarden | container + backup | `services.vaultwarden` + backup | `vaultwarden.nix`, `containers.nix` |
| SearXNG | containers core + valkey | `services.searx` + Valkey local | `searxng.nix` |
| code-server | container | `services.code-server` | `code-server.nix` |
| Home Assistant | container `privileged` | `services.home-assistant` | `homeassistant.nix` |
| Transmission | container | `services.transmission` | `transmission.nix` |
| MinePanel, mc-router, PlurrChat, fp-dash, Dashdot, Nextcloud AIO, Portainer, Dockhand, Minecraft, backup | containers | `virtualisation.oci-containers` | `containers.nix` |

**Por que nginx e não Traefik:** o módulo `services.netbird.server` do nixpkgs
gera o vhost completo (REST, gRPC de management e signal, SPA do dashboard) só
para nginx, e o certificado sai do ACME nativo. No Traefik, cada vhost vira um
router escrito à mão.

## Interruptores

Cada serviço tem um flag em `selfHost.enable.*` (`common.nix`). O default é
`true` para o que está rodando hoje via docker e `false` para o resto, para
você subir um por vez.

Ligar/desligar é só editar o `default` da option em `common.nix` e rebuildar.

---

# Migração

Três scripts, nesta ordem. Os dois primeiros **já foram rodados** — estão
aqui para você conferir e para o caso de precisar refazer.

## 1. Segredos — `./migrar-segredos.sh` (feito)

Popula `/var/lib/omega/secrets/` (`0700 root:root`, arquivos `0600`) a partir
do que já existe em `/home/nixos/self-host`. Nenhum valor de segredo aparece na
linha de comando — eles saem dos arquivos antigos ou são gerados dentro do
container.

```
/var/lib/omega/secrets/
├── netbird-datastore.key     <- store.encryptionKey do config.yaml atual
├── netbird-auth.secret       <- server.authSecret do config.yaml atual
├── netbird-turn.secret       <- gerado
├── forgejo-db.pass           <- gerado
├── forgejo-runner.token      <- runner-config.yml atual
├── vaultwarden.env           ADMIN_TOKEN
├── offen-dropbox.env         credenciais do backup
├── searxng.env               SEARX_SECRET
├── minepanel-backend.env     copiado do .env atual
├── gluetun.env               VPN + chave da API do control server
├── gluetun-webui.env         GLUETUN_API_KEY
└── netbird-client.env        setup key + URLs do NetBird
```

`netbird-datastore.key` e `netbird-auth.secret` **precisam** ser as mesmas de
hoje: a primeira descriptografa o `store.db`, a segunda autentica o relay no
management. As duas foram conferidas contra o `config.yaml` atual.

Rodar de novo é seguro: sobrescreve tudo, e nada deployed depende ainda.

## 2. Dados — `./migrar.sh` (feito)

Para os containers de origem, copia para os `StateDirectory` que o NixOS usa e
volta a subir tudo. Não precisa de `sudo`: usa o grupo `docker` para parar os
containers e para rodar um container descartável que escreve direto em
`/var/lib`.

```bash
./migrar.sh conferir   # só mostra o estado, não mexe em nada
./migrar.sh            # roda tudo
```

O que foi copiado, e como foi verificado:

| Destino | Origem | Conferência |
| --- | --- | --- |
| `/var/lib/netbird-mgmt/data/` | volume `netbird_netbird_data` | `store.db` 232 MB, `pragma integrity_check` = ok, 40 tabelas; `idp.db` e `events.db` junto |
| `/var/lib/technitium-dns-server/` | volume `netbird_dns_config` | 1063 arquivos, árvore idêntica, `dns.config` byte a byte igual |
| `/var/lib/vaultwarden/` | `vaultwarden/vw-data` | 287 arquivos, `integrity_check` = ok |
| `/var/lib/forgejo/repositories` | `/data/git/repositories` | 3 repos |
| `/var/lib/forgejo/data/` | `/data/git/lfs`, `/data/gitea/*` | lfs, attachments, avatars, packages, actions_* |
| `/var/lib/forgejo/custom/conf/` | `app.ini` do container | `internal_token`, `oauth2_jwt_secret`, `lfs_jwt_secret` |
| `/var/lib/forgejo-runner/default/` | `forgejo-runner/data` | cache |

Sobre o `custom/conf`: o módulo NixOS **gera** esses três segredos se os
arquivos não existirem. Sem copiar, todo token OAuth e todo link de LFS já
emitido deixaria de funcionar.

O dump do MySQL fica em `~/migracao-nix/dumps/forgejo.sql` (130 tabelas).
**Fora do repo de propósito** — tem hash de senha e e-mail de usuário.

Durante a cópia, `vaultwarden`, `netbird-server`, `dns-server` e `forgejo`
ficaram alguns segundos parados. O exit node (cliente NetBird dentro do
gluetun) e a malha não foram tocados, e o acesso por SSH continuou. Depois de
terminar, tudo voltou e foi reconferido por HTTPS:

```
netbird api: 401   (vivo, exige auth)
dashboard:   200
dns tech:    200
git:         200
vault:       200
searxng:     429   (rate limit do próprio SearXNG, por causa do rajão de curl)
```

## 3. Rebuild — falta fazer

Nada foi rebuildado ainda. Os containers antigos continuam no ar.

```bash
sudo nixos-rebuild switch --flake /etc/nixos#omega
```

Ou, se preferir o caminho do repo (o flake usa `flake-file`):

```bash
nix run .#write-flake && sudo nixos-rebuild switch --flake .#omega
```

Aponte o DNS **antes**: o rebuild fecha o SSH público e a NetBird é o caminho
de volta.

## 4. Banco do Forgejo — `./importar-bancos.sh` (falta fazer)

Só dá para rodar depois do primeiro boot, porque antes disso não existe
PostgreSQL na máquina. O container `forgejo-db-1` precisa continuar no ar até
lá — por isso a migração não o desliga.

```bash
./importar-bancos.sh --pgloader   # imprime o comando
./importar-bancos.sh              # roda
```

Não use `psql < dump.sql`: o `mysqldump` usa crase, que o PostgreSQL não
entende. Quem resolve é o `pgloader`, que lê o MySQL pela rede e já escreve
traduzido.

Depois de importar, `docker rm -f forgejo-db-1`.

## Ordem sugerida se algo der errado

O rebuild sobe tudo de uma vez, o que é ruim para diagnosticar. Se preferir
subir aos poucos, desligue o que ainda não quiser em `common.nix`
(`default = false`) e va ligando:

1. **Sem risco de rede**: `dashdot`, `minepanel`, `mc-router`, `PlurrChat`,
   `fp-dash` (nenhum depende de TLS ou de dado bancado).
2. **Com cópia de dados**: `vaultwarden`, `technitium`, `netbird`.
3. **Com dump/restore**: `forgejo`, `searxng`.
4. **Por último**: `gluetun` + cliente NetBird. É o único que mexe no
   roteamento, e o `nfthack` é um workaround para um bug do NetBird — vale
   confirmar que a regra continua sendo aplicada (`journalctl -u nfthack`).

## Pendências conhecidas

- **`services.netbird.relay.settings."trusted-proxies"`** dispara um aviso de
  type-check: o `freeformType` do módulo upstream usa `oneOf` sem `attrsOf`
  em volta. O valor é aplicado normalmente (dá para ver em
  `systemctl cat netbird-relay`), mas o nixpkgs avisa que isso vira erro em
  26.05. Se acontecer, tire a flag do Nix e passe `NB_TRUSTED_PROXIES` pelo
  `services.netbird.relay.environmentFile`.
- **Login do dashboard do NetBird** depende das rotas `/oauth2`,
  `/.well-known/openid-configuration`, `/nb-auth` e `/nb-silent-auth`, que o
  módulo não gera. Estão em `netbird.nix` junto de um `location ~` com
  fallback para a SPA (o `try_files ... =404` do módulo quebra links internos
  como `/peers`). É a parte mais delicada do porte: teste primeiro.
- **`sops-nix`**: os segredos ainda vivem em arquivos soltos em
  `/var/lib/omega/secrets`. O próximo passo é `sops.secrets` + `age`, que
  troca cada `environmentFile = [ (secrets "x.env") ]` por
  `config.sops.placeholder."x.env".path` sem mudar o resto.

## Não portados

- **Wiki.js**: removido a pedido — o serviço não vai mais ser usado. O
  container antigo continua no ar até o rebuild; depois pode ir para o lixo
  (`/home/nixos/self-host/wikijs` e o volume correspondente).
- **`technitium/` e `pihole/` soltos** em `self-host`: compete com o Technitium
  do NetBird pela porta 53. O `pihole` está no flake como
  `selfHost.enable.pihole`, mas **não ligue junto com o Technitium**.
- **`minecraft/`**: o `docker-compose.yml` está vazio; o serviço de Minecraft
  real é o MinePanel + mc-router. O `itzg/minecraft-server` está pronto no flake
  (`selfHost.enable.minecraft`) caso queira uma instância avulsa.
- **`watchtower`**: update automático de imagens contraria a ideia de Nix
  gerenciar versões. Os containers OCI usam tags `latest`/`sts` como hoje, então
  um `docker compose pull && nixos-rebuild` manual resolve.
- **`netbird-backup`**: o container de backup do NetBird não tem módulo NixOS
  (`offen/docker-volume-backup` não existe no nixpkgs). O de vaultwarden está
  portado como exemplo em `containers.nix`.
