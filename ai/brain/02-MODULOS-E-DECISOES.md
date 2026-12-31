# 02 · Módulos, Padrões e Decisões (ADRs)

Voltar ao [[00-INDEX]]. Topologia → [[01-ARQUITETURA-E-HOSTS]]. Regressões → [[03-BUGS-E-WORKAROUNDS]].

Formato: **decisão · porquê · evidência · como respeitar**. Nunca reverte uma decisão sem atualizar esta nota.

---

## ADR-001 · `nixpkgs` segue `chaotic/nixpkgs`

* **Decisão:** o pin `nixpkgs` é um follows-pin (`[inputs.nixpkgs] follows = "chaotic/nixpkgs"`, sem `url`), não o contrário.
* **Porquê:** garante cache binário para `linuxPackages_cachyos`, `zfs_cachyos`, `chaotic.mesa-git` e `Proton-CachyOS`. Inverter isso recompila kernel/Mesa do zero.
* **Evidência:** `.tack/pins.toml` (bloco `[inputs.nixpkgs]`); `(import ./.tack {}).nixpkgs.outPath` é idêntico a `...chaotic.inputs.nixpkgs.outPath`.
* **Como respeitar:** nunca troque esse follows por uma URL própria do nixpkgs; atualize `chaotic` (o nixpkgs vem dele).

## ADR-002 · Inputs com Cachix próprio mantêm seu `nixpkgs`

* **Decisão:** `niri`, `umbriel`, `noctalia`, `noctalia-greeter`, `luciole` **não** usam `inputs.nixpkgs.follows`.
* **Porquê:** perda de compatibilidade binária/API — caso concreto: `luciole` precisa de `gdk-pixbuf` pinado para Glycin 2.1.
* **Evidência:** `.tack/pins.toml` (blocos sem `nixpkgs` em `follows`).
* **Como respeitar:** não “uniformize” `follows` nesses inputs (nem use `[all_follow]` global, que reintroduziria o follows); se um deles quebrar, atualize o pin isolado.

## ADR-003 · Inputs pinados pelo `tack` (substitui `flake-file`)

* **Decisão:** `flake.nix` é um wrapper estável que faz `inputs = (import ./.tack) { ... }`; a declaração dos inputs vive em `.tack/pins.toml` e o lock em `.tack/pins.lock.json`. `flake.lock` não existe mais e `flake-file` foi removido.
* **Porquê:** o `tack` traz `look`/`update`/`undo`/`dedup` por pin, `follows` declarativo e lock único; `flake-file` só reescrevia `flake.nix` a partir de um attrset e ainda exigia `nix flake update` global.
* **Evidência:** `flake.nix`, `.tack/{pins.toml,pins.lock.json,default.nix}`; CLI pinada em `[inputs.tack]` e exposta como `nix run .#tack`.
* **Como respeitar:** editar pins com `tack add/rm`, atualizar com `nix run .#tack -- update` (alias Fish `pinupd`), **nunca** editar `flake.nix`/`.tack/default.nix` à mão. `nix flake update` não se aplica. Em CI, `TACK_GITHUB_TOKEN` evita rate limit da API do GitHub em pins de branch.

## ADR-004 · `import-tree` + convenção `_`

* **Decisão:** `./modules` e `./hosts` são auto-importados; arquivos com prefixo `_` são ignorados.
* **Evidência:** `flake.nix` (`inputs.import-tree ./modules`), `hosts/*/_hardware-configuration.nix`, `_disk-config.nix`, `_catalog.nix`.
* **Como respeitar:** arquivo novo em `modules/`/`hosts/` já é módulo `flake-parts`; se for artefato (hardware, disko, script de backup), prefixe com `_` e importe explicitamente. Todo arquivo novo precisa de `git add` antes de `nix flake check`.

## ADR-005 · DSL `hosts.<nome>` em vez de `nixosConfigurations` à mão

* **Decisão:** hosts declaram `system`, `roles`, `homeUser`, `monitor`, `deploy`, `nixos`, `home`; a orquestração fica em `modules/flake/hosts.nix`.
* **Porquê:** um único caminho de composição gera `nixosConfigurations`, `deploy.nodes`, `checks` e `hydraJobs` coerentes.
* **Evidência:** `modules/flake/hosts.nix` (opções + `flake.nixosConfigurations` + `deploy` + `hydraJobs`).
* **Como respeitar:** novo host = `hosts/<nome>/default.nix` com `hosts.<Nome> = { ... }`; não crie `nixosSystem` paralelo.

## ADR-006 · Roles como `deferredModule` (substituída pela ADR-033)

* **Decisão:** `roles.<nome> = { nixos = <módulo>; home = <módulo>; }` com `lib.types.deferredModule`.
* **Porquê:** permite compor o mesmo perfil em vários hosts sem avaliar `config` durante `imports` (evita *infinite recursion*).
* **Evidência:** histórico; hoje as features são `flake.modules.nixos.*`/`homeManager.*` (ADR-033).
* **Como respeitar:** módulos de role usam `roles.<nome>.nixos = { pkgs, ... }: { ... }`; nunca importe `config` dentro de `imports`.

## ADR-007 · Firewall do omega é anti-lockout

* **Decisão:** manter `22/tcp` **público** no `omega` mesmo com NetBird no mesmo host.
* **Porquê:** se o container `netbird-server` falhar, o SSH pela malha morre; a porta pública é o acesso de emergência (protegida por chave ed25519 + Fail2ban + CrowdSec).
* **Evidência:** `hosts/omega/firewall.nix`; CrowdSec LAPI em `127.0.0.1:8085` (não `:8080`, colide com Vaultwarden).
* **Como respeitar:** nunca remova `22` de `allowedTCPPorts`; preserve whitelist de `127.0.0.0/8`, `172.30.0.0/24` e `netbirdCidr` no CrowdSec/Fail2ban.

## ADR-008 · Quadlets com `pull = "missing"` + `:latest` + auto-update

* **Decisão:** containers de registry no `omega` (DNS, NetBird, `vault-mirror`) usam tag `:latest`, `pull = "missing"` e `autoUpdate = "registry"`; `podman-auto-update` roda 04:00. `darkgui-site` fica fora (imagem local Nix, `pull = "never"`).
* **Porquê:** `pull = "always"/"newer"` no boot pode subir container antes do DNS/Technitium, quebrando a resolução interna do próprio `omega`; `:latest` + `AutoUpdate=registry` mantém os serviços sempre na versão mais nova sem depender de bump manual. Decisão do operador em 2026-12-21 (substitui a política anterior de tags fixas).
* **Evidência:** `hosts/omega/services/{podman,technitium,netbird,vaultwarden}.nix`.
* **Como respeitar:** não mude para `always`/`newer`; mantenha `After/Requires = dns-server.service`; todo container de registry novo usa `:latest`, `pull = "missing"` e `autoUpdate = "registry"`.

## ADR-009 · Bind em IP da `wt0` exige `ip_nonlocal_bind`

* **Decisão:** `net.ipv4.ip_nonlocal_bind = 1` nos hosts que escutam em `100.104.x.x`.
* **Porquê:** serviços sobem antes do handshake WireGuard; sem a flag o bind falha e o serviço entra em restart loop.
* **Evidência:** `hosts/alfa/hardware/tuning.nix`, `hosts/omega/sysctl.nix`; consumidores: Immich, Beszel agent, Syncthing, llama-cpp socket (`FreeBind = true`).
* **Como respeitar:** ao criar serviço em IP `wt0`, use a flag (ou `FreeBind` em socket systemd) e libere a porta em `firewall.interfaces.wt0`.

## ADR-010 · Docker sobre ZFS com `overlay2` e `bindsTo`

* **Decisão:** `virtualisation.docker.storageDriver = "overlay2"` e `systemd.services.docker.bindsTo = [ "zfs-mount.service" ]`.
* **Porquê:** OpenZFS ≥ 2.2 suporta overlayfs nativo (evita centenas de clones ZFS); `bindsTo` impede escrita no diretório de fallback se o pool estiver desmontado.
* **Evidência:** `hosts/alfa/services/containers.nix`.
* **Como respeitar:** não volte para o driver `zfs` nem troque `bindsTo` por `requires`.

## ADR-011 · Scheduler: `scx_lavd`, sem `ananicy-cpp`

* **Decisão:** `scx-loader` com `scx_lavd` (`Auto`), `amd_pstate=active`; `ananicy.enable = false`; `gamemode` com `enableRenice = false`.
* **Porquê:** heurística de virtual deadline já cuida de jogos; `ananicy`/`renice`/governor manual conflitam e reintroduzem stutter.
* **Evidência:** `modules/system/performance.nix`, `modules/gaming/default.nix`.
* **Como respeitar:** use o pacote `game-performance` (alterna `power-profiles-daemon`); não adicione daemons de prioridade.

## ADR-012 · Greeter não fixa wallpaper/tema

* **Decisão:** `displayManager.noctalia-greeter.settings` omite `wallpaper` e `theme_mode`.
* **Porquê:** `greeter.toml` tem precedência sobre `sync.toml`; fixar valores quebra o `greeter_sync.auto_sync` do Noctalia.
* **Evidência:** `modules/desktop/greeter.nix`.
* **Como respeitar:** para mudar aparência, altere Stylix/Noctalia — não o greeter.

## ADR-013 · Bash troca para Fish só em sessão interativa

* **Decisão:** guarda de teste Bash (`$-` contém `i`, sem `BASH_EXECUTION_STRING`, sem `IN_NIX_SHELL`) antes do `exec fish`.
* **Porquê:** sem a guarda, `deploy-rs`, `scp`, `rsync` e `nix develop` quebram (bash não-interativo viraria fish).
* **Evidência:** `modules/system/shell.nix`.
* **Como respeitar:** não simplifique a condição.

## ADR-014 · deploy-rs usa binário do nixpkgs + `lib` do input

* **Decisão:** ativação usa `pkgs.deploy-rs` (cache) e apenas `lib` vem de `inputs.deploy-rs`.
* **Evidência:** `modules/flake/hosts.nix` (`deployLibFor`).
* **Como respeitar:** `omega` tem `remoteBuild = true` (aarch64); `Alfa` usa `hostname = localhost` e `fastConnection = true`.

## ADR-015 · `desktop` é uma opção enum única

* **Decisão:** `options.desktop` (`kde|gnome|cosmic|niri|mango|umbriel|hyprland`, default `umbriel`) controla sessão, greeter e caches.
* **Evidência:** `modules/flake/hosts.nix` (`hosts.<Nome>.desktop` → `config.host.desktop`), `modules/system/caches.nix` (caches por feature `desktop-*`).
* **Como respeitar:** não habilite dois compositores ao mesmo tempo; adicione novo ambiente no enum + `shellSessions` + módulo `interfaces/<nome>.nix`.

## ADR-016 · Segredos só via `sops.templates` em arquivos de ambiente

* **Decisão:** serviços que precisam de `.env` (containers, Miniflux, SearXNG, Vaultwarden, rclone) recebem `environmentFile` apontando para `config.sops.templates."<nome>.env".path`.
* **Porquê:** interpolar segredo em `environment = { ... }` grava texto plano em `/nix/store`, legível por qualquer usuário local.
* **Evidência:** `sops.templates."{netbird-proxy,searxng,vaultwarden,technitium,miniflux-admin,vault-mirror}.env"`.
* **Como respeitar:** nunca `export VAR=${config.sops...}` em `environment`; nunca `sops -d`.

## ADR-017 · Índice estrutural próprio para o Graphify

> **Superado pela [[#ADR-044]]** — `graphify-nix`, `ai/graphify-nix.py`, `.graphifyrc` e `pkgs/graphify-nix.nix` foram removidos em 2026-12-27; use `rg -n` e `ai/brain/`.

* **Decisão:** `ai/graphify-nix.py` extrai a estrutura Nix e grava `graphify-out/graph.json`; `graphify cluster-only` gera comunidades/relatório.
* **Porquê:** Graphify 0.9.91 não tem gramática Nix (`.nix` fora de `CODE_EXTENSIONS`); `.graphifyrc` só remapeia extensões para linguagens já suportadas. Sem isso, `graphify query` ignoraria 100 % dos módulos.
* **Evidência:** `ai/graphify-nix.py`, `.graphifyrc`, `graphify-out/graph.json` (gerado/ignorado no Git).
* **Como respeitar:** reindexe após mudanças estruturais; ajuste o extrator quando criar novas convenções (nova opção, novo tipo de serviço).

## ADR-018 · Duas memórias com papéis distintos

* **Decisão:** `ai-memory` (wiki de sessão em `~/.local/share/ai-memory`, serviço systemd do usuário) e `ai/brain/` (Markdown versionado no repo) coexistem.
* **Porquê:** sessão/handoff é volátil e por máquina; arquitetura/decisão precisa viajar com o commit e sobreviver a compactação.
* **Evidência:** `modules/dev/home.nix` (serviço `ai-memory`, `mcp.servers.ai-memory`), `ai/brain/`.
* **Como respeitar:** não duplique vaults Obsidian; `ai/brain/` é pasta de notas do repo (compatível com Obsidian, sem `.obsidian/` versionado).

## ADR-019 · Retenção do sanoid só semanal (~1 mês)

> **Superado pelo [[#ADR-023]]** — o Sanoid foi removido e não há mais snapshots automáticos.

* **Decisão:** `hosts/alfa/hardware/storage.nix` usa `weekly = 4` e `hourly/daily/monthly = 0` no `templates.default`.
* **Porquê:** snapshots hourly+daily+monthly retinham ~368 GB de dados já sobrescritos (updates de jogos, `data.img` de VMs). `weekly = 4` cobre ~28 dias, que é o horizonte de rollback realmente usado.
* **Evidência:** `zfs list -o space` (`usedsnap` 368G em `zpool/home` com pool em 81 %); `services.sanoid.templates.<n>` é submodule *freeform*, então `weekly` é aceito mesmo sem opção tipada no módulo NixOS.
* **Como respeitar:** `hourly`/`daily`/`monthly` em `0` fazem o autoprune apagar snapshots desses tipos (inclusive legados); não reintroduza `monthly` sem revisar o custo em espaço. Conferir com `zfs list -t snapshot -o name,used -r zpool/home`.

## ADR-020 · Tuning do Technitium com ACL estreita, cache previsível, dual-stack IPv6 e imagem `:latest` com auto-update

* **Decisão:** `hosts/omega/services/technitium.nix` usa ACL de recursão só de loopback + `172.30.0.0/24` + `netbirdCidr` + IPv6 local, bridge `netbird` dual-stack (`fd00:172:30::/64` com `ipv6 = true` e `ip6 = "fd00:172:30::53"` em `podman.nix`/`technitium.nix`, NAT66 pelo Netavark e `firewall.nix` espelhando IPv6), `ipv6Mode=Enabled`, recursão nativa sem forwarders (`forwarders=false`), `dnssecValidation=true`, Secondary ROOT Zone (RFC 8806, `zoneTransferProtocol=Tcp`, `validateZone=true` com ZONEMD), `randomizeName=false`, `qnameMinimization=true`, `locallyServedDnsZones=true`, `eDnsClientSubnet=false`, TTL mínimo/negativo/falha de `60 s` e máximo `1 dia`, `serveStaleMaxWaitTime=0`, prefetch `10/10`, `resolverRetries=2`, `resolverTimeout=1500 ms`, `resolverConcurrency=2`, `resolverMaxStackCount=16`, `maxConcurrentResolutionsPerCore=100`, `clientTimeout=4000 ms`, `enableInMemoryStats=false`, buffers UDP de 4096 KB com `rmem_max/wmem_max=8 MB`, blocklists HaGeZi (`PRO++`, `TIF`, `DoH`, `Gambling` e trackers `native.*` por fabricante) via mirror oficial `hagezi-mirror.dnsbunker.org` atualizadas a cada `8 h`, router DoH no Traefik com `doh-rate-limit` (`500/200`), healthcheck em `/api/dnsClient/healthCheck` e imagem `latest` com `autoUpdate = "registry"` (ver ADR-008). O host `omega` usa só `172.30.0.53` (`hosts/omega/default.nix`) e NTP por IP (`162.159.200.1`/`162.159.200.123`).
* **Porquê:** RFC1918 amplo numa VPS pode abrir recursão para a rede do provedor; sem IPv6 na bridge Podman, `ipv6Mode=Enabled` causava timeouts no fallback. Recursão nativa elimina dependência de terceiros (o operador decidiu não usar Quad9/Cloudflare) e, com QNAME minimization, cada root/TLD/autoritativo vê só o necessário; o custo é consulta em texto claro na porta 53 e latência maior no cache frio. A Secondary ROOT Zone local poupa a ida aos root servers e cai para root hints se a transferência expirar/falhar; `dnssecValidation=true` valida localmente com o trust anchor embutido (o RRSIG expirado de `terradns.org` que quebrava `fitgirl-repacks.site` já foi corrigido pelo domínio; se outro domínio específico quebrar, usar NTA por domínio com Conditional Forwarder `this-server` + `dnssecValidation=false`, nunca desligar a validação global). `serveStaleMaxWaitTime=200` e `cachePrefetchTrigger=30` empatado com `cacheMinimumRecordTtl=30` travavam a navegação e causavam loop de prefetch; `rate-limit` 100/50 derrubava rajadas DoH; `resolverConcurrency=2` e `clientTimeout=4000 ms` seguem a recomendação do mantenedor para recursão. NTP por IP evita o loop em que relógio errado quebra DNSSEC e impede sincronizar o horário.
* **Evidência:** `hosts/omega/services/{technitium,podman,traefik}.nix`, `hosts/omega/firewall.nix`, `hosts/omega/services/restic.nix` (exclui `cache.bin`), `hosts/omega/default.nix`, API 15.6 (`forwarders=false`, `dnssecValidation`, `zoneTransferProtocol`/`validateZone` em `zones/create`) e documentação oficial do Technitium (APIDOCS, blog da Secondary ROOT Zone RFC 8806, discussão #2084 do mantenedor).
* **Como respeitar:** não reintroduza forwarders nem `nameservers` externos no omega; mantenha `dnssecValidation=true` e use NTA apenas por domínio quando necessário; não reintroduza `10/8`, `172.16/12` ou `192.168/16` na ACL; mantenha `ct state established,related accept` no `forward-filter` do `omega-dns-isolation`; mantenha `cachePrefetchTrigger` menor que `cacheMinimumRecordTtl` e `autoUpdate = "registry"` em `dns-server`; ao alterar subnets da bridge `netbird`, lembre de recriar a rede no Podman (`podman network rm netbird`).

## ADR-021 · `ncro` na frente dos substituters

* **Decisão:** `modules/system/caches.nix` centraliza o catálogo `cacheProviders` (`urls`, `keys`, `priority`), expõe a opção tipada `caches.providers` (alimentada por `caches` nos dois hosts e estendida por `desktop-caches` no `Alfa` e `desktop-niri` quando ativo) e sobe o `ncro` (`github:manic-systems/ncro`) em `127.0.0.1:8081` (a `8080` é do `llama-cpp` no `Alfa` e do `Vaultwarden` no `omega`) como **único substituter** do Lix (`nix.settings.substituters = lib.mkForce [ "http://127.0.0.1:8081" ]`), com `socketActivation = true` (socket systemd segura a porta durante restart/boot) e `trusted-public-keys` único derivado do catálogo. O `VictoriaMetrics` no `omega` raspa `/metrics` do `ncro` em `127.0.0.1:8081` (`omega`) e em `${alfaIp}:8081` (`Alfa`, via `systemd-socket-proxyd` em `modules/services/observability.nix` na `wt0`).
* **Porquê:** o `ncro` só roteia/cacheia todos os narinfos se for o único substituter; caches HTTPS diretos na lista (inclusive os acrescentados por padrão pelo NixOS/chaotic/niri) duplicam consultas e desviam do proxy. Com múltiplos upstreams, o `ncro` corre HEADs de `.narinfo` em paralelo, persiste rotas vencedoras em SQLite (EMA `latency_alpha = 0.25`, `ttl = "6h"`, `negative_ttl = "5m"`), faz streaming de NAR sem disco (`write_timeout = "300s"` para kernels/Mesa grandes) e usa `fallback_cache` em `https://cache.nixos.org` como último recurso fora do circuito de cooldown. `mass_query` (`max_concurrent_races = 96`, `per_upstream_max_inflight = 12`) equilibra com `http-connections = 50` do Lix. `mesh` fica desligado (`Alfa` `x86_64-linux` × `omega` `aarch64-linux` não compartilham store paths e o gossip por menor latência contaminaria rotas entre rede residencial e Oracle Cloud); `discovery` fica desligado (sem `nix-serve` mDNS).
* **Evidência:** `modules/system/caches.nix`, `modules/desktop/sessions/niri/default.nix`, `modules/services/observability.nix`, `hosts/omega/services/observability.nix`, `.tack/pins.toml` (`[inputs.ncro]`, `follows.nixpkgs`).
* **Como respeitar:** `ncroPackageFor` em `modules/system/caches.nix` intercepta `rustPlatform.buildRustPackage` via `pkgs.callPackage "${inputs.ncro}/nix/package.nix"` para apontar `cargoLock.lockFile` para `${inputs.ncro.outPath}/Cargo.lock`, mantendo o `src` de `lib.fileset.toSource` original (evita falha de avaliação pura no Lix / CI). Nunca defina `services.ncro.settings.upstreams` fora de `caches.nix` (listas TOML não mesclam) nem adicione `nix.settings.substituters` direto em outro módulo: adicione provedores apenas em `cacheProviders` e ligue-os via `caches.providers` (o `mkForce` do ncro único depende disso; `trusted-public-keys` também é `mkForce` do catálogo). Todo cache declarado nos inputs (`aagl`/`chaotic` lidos de `nixConfig`; `sops-nix` → `cache.thalheim.io`; `tack` → `cache.manic.systems`; `optiscaler-client`; `niri`; `zen-browser`; `punktfunk`; `noctalia`/`umbriel`/`luciole`) precisa estar no catálogo, senão o Lix não baixa os paths desses apps com o ncro como único substituter. `addUpstreamPublicKeys` fica `false` porque as chaves já vêm do catálogo; `ncro-netbird` expõe a porta `services.ncro.port` (`8081`, HTTP completo incluindo `/metrics`) apenas na `wt0` (malha confiável) no `Alfa` — nunca exponha publicamente.

## ADR-022 · WebDAV no `omega` atrás do Traefik com senha no `sops` (substituído pela ADR-043)

* **Decisão:** `hosts/omega/services/webdav.nix` habilita `services.webdav` (hacdias/webdav, `5.17.x`) escutando só em `127.0.0.1:8093`, servindo `/srv/webdav` (`0750 webdav:webdav` via tmpfiles) com usuário `gui`, permissões `CRUD` e `listing.enabled`. A senha fica em `secrets/omega.yaml` (`webdav/password`) e entra no processo como `password = "{env}WEBDAV_PASSWORD"` a partir de `sops.templates."webdav.env"` ligado em `services.webdav.environmentFile`. A rota ``Host(`webdav.${domain}`) || Host(`dav.${domain}`)`` é declarada em `services/traefik.nix` com middlewares `rate-limit` + `sec-headers` (sem `compress`).
* **Porquê:** basic auth é o único método suportado pelo upstream; colocar a senha em `settings.users[].password` a escreveria em `/nix/store` (legível por qualquer usuário local). Escutar em loopback deixa o Traefik como único caminho de entrada (TLS Let's Encrypt já pronto) e permite confiar em `behindProxy` para logar o IP real. Porta 8093 porque 8090–8092 são Beszel/Glance/Miniflux. `compress` fica de fora para não mexer em respostas parciais/binárias (`PATCH` SabreDAV, ranges).
* **Evidência:** `nix eval .#nixosConfigurations.omega.config.services.webdav.settings` (porta 8093, `{env}WEBDAV_PASSWORD`), rota avaliada com ``Host(`webdav.darkgui.com.br`) || Host(`dav.darkgui.com.br`)``; `sops -d --extract '["webdav"]["password"]'` confirma a chave; `nix build .#nixosConfigurations.omega.config.system.build.toplevel --dry-run` rc=0; `nix flake check --no-build --all-systems` rc=0.
* **Como respeitar:** não troque `{env}WEBDAV_PASSWORD` por senha literal; se rotacionar, use `sops set --value-file secrets/omega.yaml '["webdav"]["password"]' <arquivo-json>` e reinicie `webdav`. Não habilite `tls`/`cert`/`key` no serviço (TLS é do Traefik). O jail `fail2ban.traefik-auth` já cobre brute force nos 401; `ProtectSystem = "strict"` exige que qualquer novo diretório servido entre em `ReadWritePaths`. DNS não precisa de registro novo: existe wildcard público e split-horizon `*.<domínio>` no Technitium.

## ADR-023 · Snapshots automáticos do ZFS desligados no `Alfa`

* **Decisão:** `hosts/alfa/hardware/storage.nix` não configura mais `services.sanoid` nem instala `httm`; nenhum snapshot é criado ou podado automaticamente. `autoScrub`, `trim` e as notificações do ZED continuam ativos.
* **Porquê:** mesmo com a retenção semanal do ADR-019 o `zpool/home` retinha ~16 GB de blocos já sobrescritos (updates de jogos, `data.img` de VMs) num pool apertado, e o `httm` existia apenas para navegar esses snapshots — restore de arquivo no dia a dia não é usado.
* **Evidência:** `zfs list -H -o name,usedbysnapshots` antes da limpeza: `zpool/home` 16.0G, `zpool/var` 573M; `systemctl is-active sanoid.timer` = `active` até a remoção.
* **Como respeitar:** para ponto de restauração pontual use `zfs snapshot zpool/home@<nome>` manual; se reativar automação, comece com `weekly = 1` e confira `zfs list -o space`. Os datasets `zpool/docker/*` (~7 GB de clones órfãos do driver `zfs` legado, hoje `overlay2`) não são snapshots automáticos e só saem com `zfs destroy -r`.

---

## ADR-024 · Arquitetura dendritic com registro de features

* **Decisão:** todo arquivo `.nix` de `modules/` e `hosts/` é um módulo `flake-parts` que registra features em `config.nixos.<nome>` / `config.home.<nome>` (tipo `lazyAttrsOf deferredModule`). Nenhum arquivo importa outro por caminho; o `import-tree` auto-importa tudo.
* **Porquê:** elimina as duas árvores espelhadas (`modules/nixos` + `modules/home-manager`) com nomes repetidos, permite que uma feature tenha as duas metades no mesmo arquivo ou pasta, e deixa o conteúdo de um host declarativo (`nixos.alfa`).
* **Evidência:** `modules/flake/registry.nix`, `modules/flake/hosts.nix` (`featuresOf`), `modules/desktop/*/{nixos,home}.nix`. Verificado que `lib.types.deferredModule` mescla via `imports` (teste de 5 linhas com `lib.evalModules`).
* **Como respeitar:** registre a feature, não o caminho. As duas metades (`flake.modules.nixos.*` e `flake.modules.homeManager.*`) ficam no mesmo arquivo; quando o arquivo cresce, ele vira uma pasta com `default.nix` (a feature) e arquivos por concern (`keybinds.nix`, `palette.nix`) — todos declarando o mesmo nome de feature. Arquivos `_`-prefixados continuam fora do auto-import e servem só a dados (ex.: `hosts/omega/services/_catalog.nix`); lógica reutilizável vira feature com opção tipada (ex.: `cloud-backup`).

## ADR-025 · Bundles substituem `roles`; `desktop` deixa de ser enum

* **Decisão:** cada host lista **todas** as suas features em `modules`/`homeModules`, sem camada de bundles/perfis. A opção `options.desktop` (enum) também foi removida: o compositor ativo é a própria entrada `desktop-<wm>` na lista. `hosts.<h>.desktop` é informativo e vira `hostDesktop` em `specialArgs`.
* **Porquê:** o enum vivia no escopo flake-parts e era lido como `config.desktop` em 14 arquivos. Depois da remoção do enum, os `bundles` mantinham 3 saltos até saber o que uma máquina roda (`host` → `bundles/*.nix` → feature); com 2 hosts, listar direto deixa 1 salto e elimina 45 linhas de indireção.
* **Evidência:** `hosts/alfa/default.nix` e `hosts/omega/default.nix` (manifestos com comentários por grupo), `modules/desktop/greeter.nix` (sem enum), `modules/desktop/*.nix` (`initial_session.command`), `modules/flake/hosts.nix` (`hostDesktop`).
* **Como respeitar:** para trocar de compositor, troque a entrada nas duas listas do host (`modules` e `homeModules`) e mantenha `hosts.<h>.desktop` coerente. Desktops com display manager próprio usam `desktop-autologin` no lugar de `desktop-greeter`. Ao adicionar uma feature, registre-a no manifesto de **cada** host que deve recebê-la.

## ADR-026 · Guard semântico de refactor em vez de hash exato

* **Decisão:** mudanças estruturais são validadas comparando um dump canônico de opções (`environment.systemPackages`, `etc`, `systemd.*`, `fileSystems`, `nix.settings`, `sops.*`, `home.*`) entre duas revisões, não o `drvPath` byte a byte.
* **Porquê:** a ordem de definição das listas muda o `drvPath` sem mudar o sistema — o primeiro teste mostrou `man-paths` com os mesmos 199 pacotes em ordem diferente, e cada onda revisou dezenas de arquivos.
* **Evidência:** dumps idênticos nas ondas 2 (moves) e 3 (splits); ondas 1 e 4 divergiram apenas em ordem de `kernelParams` e no conjunto de pacotes intencionalmente alterado (omega perdeu tooling de dev).
* **Como respeitar:** ao mover código, o diff do dump deve ser vazio; se aparecer algo, investigue antes de commitar.

## ADR-027 · `lib/` próprio e `just` como interface de operação

* **Decisão:** ~~`lib/default.nix` expõe helpers puros em `specialArgs.customLib`~~ (removido em 2026-12-07: nenhum módulo consumia, ver ADR-034). `modules/flake/tooling.nix` expõe `apps.check` e `apps.drift`; o `justfile` é a interface humana (`just check|fmt|switch|boot|omega|diff|drift|pin`).
* **Porquê:** os comandos estavam espalhados em aliases Fish de três camadas (`modules/shell.nix`, `modules/desktop/apps.nix`, `hosts/alfa/default.nix`) e o CI repete passos que ninguém roda localmente.
* **Evidência:** `lib/default.nix`, `modules/flake/tooling.nix`, `justfile`; `nix run .#check` reproduz `nixfmt`+`statix`+`deadnix`+`nix flake check`+dry-build.
* **Como respeitar:** adicione receita nova no `justfile` e a lógica em `apps.*`; não crie alias Fish para operação de repositório.

## ADR-028 · Technitium permanece em container Podman

* **Decisão:** o DNS do `omega` continua sendo o quadlet `dns-server` (`technitium/dns-server:latest`, IP `172.30.0.53`, `pull = "missing"`). A tentativa de rodar o pacote `technitium-dns-server` como serviço systemd nativo foi implementada (`d898e50`) e **revertida** (`2ec0d1f`).
* **Porquê:** a versão nativa exigia `chown` do diretório de dados do container, mudava o endereço de `.53` para `.1` (gateway da bridge) em sete consumidores e alterava a rota DoH do Traefik de `.53:80` para `.1:5380` — risco alto num caminho crítico sem ganho operacional que justifique. O módulo do nixpkgs usa `DynamicUser`, o que complica reaproveitar o estado já existente.
* **Evidência:** estado atual idêntico ao commit `cfcc18f` (dump canônico de opções vazio nos dois hosts); `virtualisation.quadlet.containers` contém `dns-server` com a imagem `:latest` + `autoUpdate = "registry"` e `networking.nameservers = [ "172.30.0.53" ]`.
* **Como respeitar:** não reintroduza o serviço nativo nem `pull = "always"/"newer"`. Se um dia migrar de novo, comece por um host de teste e mantenha `172.30.0.53` (endereço na bridge) para não tocar nos consumidores.

---


## ADR-029 · Noctalia v5 dividido por superfície e paleta Format 2 pura

* **Decisão:** `modules/desktop/noctalia/` separa `default.nix` (pacote, systemd, `extraPackages`, plugins, chave de storage, reset único de overrides da GUI), `shell.nix` (`[shell]`), `bar.nix` (`[bar.*]`, `[dock]`, `[widget.*]`), `services.nix` (notificação, idle, calendário, brilho, clima, hooks), `lockscreen.nix` e `palette.nix` (`[theme]`, `[wallpaper]`, `[backdrop]`). Os caches `noctalia.cachix.org` e `umbriel.cachix.org` ficam centralizados em `modules/system/caches.nix`. `stylix.targets.noctalia.enable` fica `false`; `programs.noctalia.customPalettes.stylix` é gerada diretamente em Format 2 (`version = 2`, chaves `snake_case`) com `dark` (do `config.lib.stylix.colors.withHashtag`) e `light` (de `tokyo-night-moon-light.yaml`).
* **Porquê:** `flake.modules.homeManager.<feature>` é `deferredModule` e mescla por `imports`; o alvo do Stylix injeta chaves legadas Format 1 (`mPrimary`) apenas para `.dark`, quebrando a consistência com o schema Format 2 do Noctalia v5.
* **Evidência:** `modules/desktop/noctalia/*.nix`, `modules/system/caches.nix`, `ai/AGENTS.md` §1.3 (dividir acima de ~250 linhas).
* **Como respeitar:** cada chave de `programs.noctalia.settings` tem um dono único; chave nova entra no arquivo da superfície correspondente; não reative `stylix.targets.noctalia.enable` enquanto o upstream do Stylix gerar Format 1.

## ADR-030 · Plugins do Noctalia pinados pelo flake

* **Decisão:** `inputs.noctalia-plugins = github:noctalia-dev/official-plugins` e `inputs.noctalia-community-plugins = github:noctalia-dev/community-plugins`, ambos `type = "fetch"`; `[plugins].source` declara as duas fontes como `path` (store, somente-leitura); `auto_update = "none"`. (Até 2026-12-07 a `community` era `git` sem pin.)
* **Porquê:** o default (`auto_update = "all"`) faz `git pull` a cada 6 h fora do Nix — um plugin pode quebrar sem commit. Com a fonte `path`, a versão acompanha o `pins.lock.json` e o rollback funciona.
* **Trade-off:** uma lista explícita de `plugins.source` **substitui** as fontes default; por isso `community` é redeclarada. Nada atualiza sozinho: atualize com `tack update noctalia-plugins noctalia-community-plugins`.
* **Evidência:** `.tack/pins.toml` (`[inputs.noctalia-plugins]`), `modules/desktop/noctalia/default.nix`.

## ADR-031 · Luciole é o handler de `inode/directory` e o terminal padrão é o kitty

* **Decisão:** `xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop"` e `xdg.terminal-exec.enable` com `settings.default = [ "kitty.desktop" ]`.
* **Porquê:** instalar o Luciole não muda o handler padrão (quem decide é o portal), e "abrir terminal aqui" depende de `xdg-terminal-exec` — sem ele só o `terminal_command` interno do Luciole funcionava.
* **Evidência:** `modules/desktop/luciole.nix`, `modules/desktop/shell.nix`; docs do Luciole (`file-picker`, `opening-files`).
* **Como respeitar:** o Dolphin continua instalado (apps KDE); trocar o FM = trocar uma linha no `mimeApps`.

## ADR-032 · Noctalia sobe depois de `umbriel-session.target`

* **Decisão:** `wayland.systemd.target = "umbriel-session.target"` no `home.desktop-umbriel`.
* **Porquê:** o módulo HM do Noctalia monta a unit com `PartOf/After/Before/WantedBy = config.wayland.systemd.target`; o default (`graphical-session.target`) não expressa a ordem "compositor pronto → shell". `umbriel.service` é `Before=umbriel-session.target`, então apontar para ele garante a ordem e o encerramento junto da sessão.
* **Evidência:** `modules/desktop/sessions/umbriel/default.nix`, unit `umbriel.service` (`data/umbriel.service.in`), opção `wayland.systemd.target` do Home Manager.
* **Como respeitar:** ao trocar o compositor do host, ajuste esse target (ex.: `niri-session.target`); target inexistente = shell nunca sobe.

## ADR-033 · `flake.modules` do flake-parts substitui o registro próprio

* **Decisão:** as features passam a ser `flake.modules.nixos.<nome>` e `flake.modules.homeManager.<nome>` (importando `inputs.flake-parts.flakeModules.modules` em `modules/flake/registry.nix`), no lugar das opções próprias `nixos`/`home`.
* **Porquê:** é a convenção da comunidade dendritic (flake-parts, Dendrix), expõe os módulos como output do flake e remove código de wiring próprio. A semântica de mescla por nome é a mesma.
* **Evidência:** `modules/flake/registry.nix`, `modules/flake/hosts.nix`; derivações comparadas com `nix-diff`: só mudou a **ordem** de fragmentos mesclados (ex.: linhas do `tmpfiles.d`), não o conteúdo (ADR-026).
* **Como respeitar:** nunca declare `nixos.<x>`/`home.<x>` no topo de um arquivo; use os nomes completos.

## ADR-034 · Sem `specialArgs`: closure + opção tipada `host.*`

* **Decisão:** `nixosSystem` e o Home Manager não recebem mais `specialArgs`/`extraSpecialArgs`. `inputs` e `inventory` entram por closure (argumentos do módulo flake-parts do arquivo); `hostUser`/`hostDesktop`/`hostMonitor` viraram a opção NixOS `host.{name,user,desktop,monitor}` (`readOnly`, tipada em `modules/flake/hosts.nix`), lida no HM via `osConfig.host`.
* **Porquê:** `specialArgs` é invisível ao sistema de tipos e à documentação de opções; metade dos arquivos já usava closure, a outra metade `specialArgs`. Uma forma só reduz acoplamento. `customLib` nunca era consumido.
* **Como respeitar:** precisa de dado do host? leia `config.host.*` (NixOS) ou `osConfig.host.*` (HM) e inclua `config`/`osConfig` nos argumentos do módulo. Precisa de input? use o `inputs` do módulo flake-parts externo do arquivo.

## ADR-035 · Features reutilizáveis de hardware e IA; ZFS e chaotic ficam no host

* **Decisão:** `modules/hardware/intel-arc.nix` (`hardware-intel-arc`), `modules/hardware/audio-lowlatency.nix` (`audio-lowlatency`), `modules/services/llama-cpp.nix` e `modules/services/open-webui.nix`. A regra BT com MAC foi para `hosts/alfa/hardware/peripherals.nix`. ZFS (`storage.nix`), boot/kernel e o `imports` do `chaotic` continuam em `hosts/alfa/`.
* **Porquê:** GPU, áudio e IA são features que outro host ativaria por nome; o ZFS é amarrado ao pool/datasets do Alfa e o chaotic é decisão de host (mantido como está por escolha do usuário).
* **Evidência:** `services.pipewire.wireplumber.extraConfig` idêntico antes/depois (comparação JSON via `nix eval`).
* **Dependência implícita:** `hardware-intel-arc` usa `chaotic.mesa-git`, então o host precisa importar `inputs.chaotic.nixosModules.default`.

## ADR-036 · Lix do branch main (`lixPackageSets.git`)

* **Decisão:** `nix.package`, `nix-eval-jobs` e `nix-fast-build` vêm de `lixPackageSets.git` (2.97-pre) nos dois hosts e no devShell.
* **Porquê:** pedido do usuário; o snapshot já está no cache.nixos.org (x86_64 e aarch64) e os dois hosts avaliam com ele.
* **Como respeitar:** remotos só por `ssh-ng://` (o `ssh://` sai na 2.97; o deploy-rs do omega já usa `ssh-ng` por `remoteBuild = true`). `nix copy`/`path-info` não constroem mais sozinhos.

## ADR-037 · srvos no omega com opt-outs explícitos

> **Superado pela [[#ADR-044]]** — o input `srvos` e `modules/system/server.nix` foram substituídos em 2026-12-27 pelas opções nativas equivalentes direto em `hosts/omega/default.nix`.

* **Decisão:** feature `server` (`modules/system/server.nix`) importa `srvos.nixosModules.server`.
* **Porquê:** watchdog do systemd, sem emergency mode, daemon do Nix em batch/idle e closure sem docs/fontes/xdg.
* **Opt-outs:** `mutableUsers = true` (senha local do sudo-rs), `wait-online` religado (NetBird/Traefik/backups dependem do `network-online.target`), sem `userborn`, sem `networkd`, `hostId = null`, ping bloqueado, `trusted-users` só root, `min/max-free` do repo. O `time.timeZone` da feature `base` é definido sem `mkDefault` para vencer o `UTC` do srvos.
* **Alfa:** perfil `desktop` do srvos rejeitado (traria snapshots ZFS automáticos, networkd, userborn e `@wheel` confiável); só o daemon do Nix em `idle` (feature `performance`) e os `known_hosts` de forges (feature `security`) foram copiados.
* **Como respeitar:** ao atualizar o pin do srvos, comparar o omega com `nvd`/eval antes do deploy; não remover os opt-outs sem decidir a migração correspondente.

## ADR-038 · nixos-facter no Alfa, condicionado ao relatório

* **Decisão:** `hosts/alfa/hardware/facter.nix` liga `hardware.facter.reportPath` só quando `facter.json` existe; `detected.dhcp` desligado (rede é do NetworkManager).
* **Porquê:** o relatório exige root (`just facter`); sem ele a derivação do Alfa fica idêntica.
* **Estado:** relatório gerado; `hardware-configuration.nix` ficou só com ZFS, mounts e `usb_storage`/`usbhid`/`sd_mod` (o facter não os lista). CPU (`kvm-amd`, microcode, `amd_pstate=active`), `ahci`/`nvme`/`xhci_pci` e `hostPlatform` vêm do facter; conjunto de módulos e parâmetros igual ao de antes.
* **Como respeitar:** não redefinir `nixpkgs.hostPlatform` no host (conflita com o do facter). Hardware novo → `just facter` + `just facter-diff`.
* **Rejeitado:** Lanzaboote — quebra um patch de boot usado pelo usuário; o Secure Boot segue com `sbctl sign` no `extraInstallCommands`.

## ADR-039 · Observabilidade declarativa com Grafana + VictoriaMetrics + VictoriaLogs + Alloy

* **Decisão:** feature reutilizável `observability` (`modules/services/observability.nix`) habilita exporters Prometheus (`node`, `systemd`, `wireguard`, e por host `postgres`/`mysqld`/`zfs`) + `services.alloy` enviando `journald` (e `/var/log/traefik/access.log` com estágio `loki.process` no `omega`) para o hub no `omega` (`hosts/omega/services/observability.nix`), que roda `services.victoriametrics` (`127.0.0.1:8428`, retenção `30d`, incluindo scrape do próprio Grafana em `:3003` e do Alloy em `:12345`), `services.victorialogs` (`:9428`, `wt0`, retenção `30d`) e `services.grafana` (`127.0.0.1:3003`, `grafana.darkgui.com.br` `wt0-only`, `server.enforce_domain = true`). O Grafana provisiona declarativamente 14 plugins (`prometheus`, `victoriametrics-logs-datasource`, `victoriametrics-metrics-datasource`, `grafana-metricsdrilldown-app`, `grafana-polystat-panel`, `marcusolsson-dynamictext-panel`, `volkovlabs-echarts-panel`, `grafana-clock-panel`, `volkovlabs-variable-panel`, `marcusolsson-json-datasource`, `marcusolsson-calendar-panel`, `grafana-github-datasource`, `volkovlabs-form-panel`, `yesoreyeram-infinity-datasource`), 4 datasources (`VictoriaMetrics` PromQL default, `VictoriaMetrics (MetricsQL)` nativo, `VictoriaLogs` e `Infinity` com `allowedHosts` locais/GitHub, e `prune = true`), 12 dashboards em `_dashboards/` (6 curados `01`–`06` + 6 derivados de modelos oficiais/catálogo: `07` Node Exporter Full `1860`, `08` Traefik Official Standalone `17346`, `09` VictoriaMetrics single-node `10229`, `10` VictoriaLogs single-node `22084`, `11` Gatus e `12` ntfy App; `volkovlabs-variable-panel`/`polystat`/eixo duplo corrigido/sem `_time:` fixo e barra de navegação cruzada; provider `file` somente leitura com `allowUiUpdates = false` e `disableDeletion = true`) e 14 regras de alerta com `runbook_url` para o dashboard alvo e contact points `ntfy`/`ntfy-critical` usando `?template=grafana` + roteamento por `severity = critical`, além de SQLite com WAL/shared cache, hardening (`cookie_samesite = "strict"`, sem feed/snapshots externos) e UX (`pt-BR`, `America/Bahia`, `home_page = "/d/infra-overview"`).
* **Porquê:** complementa Beszel (host) e Gatus (uptime) com métricas internas de Traefik (incluindo access log `400-499` e `500-599`), CrowdSec, Gatus (incluindo expiração TLS), Forgejo, Miniflux, ntfy, PostgreSQL, MySQL, `node_exporter` (CPU/RAM/ZFS ARC), `zfs_exporter`, além de logs centralizados e self-monitoring da própria stack, sem o peso/PHP/estado imperativo do Zabbix. O `llama-cpp` fica fora do scrape em modo router porque `/metrics` sem `?model=` retorna HTTP 400 e acordaria modelos na VRAM. `content_security_policy` permanece desligado porque bloqueia o JS dinâmico de `volkovlabs-echarts-panel` e `marcusolsson-dynamictext-panel`.
* **Segurança & backup:** `/metrics` de Forgejo (`git.*`), Gatus (`status.*`) e Miniflux (`rss.*`) ficam protegidos por routers `wt0-only` no Traefik (`priority = 100`). `/var/lib/grafana` entra no Restic; `/var/lib/victoriametrics` e `/var/lib/victorialogs` ficam fora por volume e volatilidade. `secret_key` do Grafana usa `$__file{/var/lib/grafana/secret_key}` gerado no `preStart` (evita segredo no `/nix/store`).
* **Evidência:** `modules/services/observability.nix`, `hosts/omega/services/observability.nix`, `hosts/omega/services/_dashboards/*.json`, `hosts/omega/services/traefik.nix`, `hosts/alfa/default.nix`.
* **Como respeitar:** manter `pkgs.grafanaPlugins.prometheus` em `services.grafana.declarativePlugins` (definir `declarativePlugins` sobrescreve os plugins pré-instalados); manter `/metrics` bloqueado nos routers públicos do Traefik; não ativar `security.content_security_policy` enquanto plugins ECharts/Dynamic Text estiverem ativos; nunca incluir bancos de séries/logs no Restic. Dashboards são somente leitura no provider `file`: edite os JSON em `hosts/omega/services/_dashboards/` (modelos `1860`/`17346`/`10229`/`22084` adaptam datasource `uid = victoriametrics` e variáveis `host`/`job`; ao atualizar um modelo upstream, reaplique a adaptação).

## ADR-040 · Stack de IA centralizada em `modules/dev/ai/` com SSOT de skills, MCPs, guard e modelos

* **Decisão:** toda a configuração de IA (agentes `antigravity`, `opencode`, `claude`, registro `programs.mcp`, `ai-memory`/`graphify`, `zed`, pacotes IA, `llama-cpp` e `open-webui`) vive consolidada em `modules/dev/ai/`, preservando o vínculo à feature `dev` (`llama-cpp` e `open-webui` mantêm suas features NixOS independentes, ADR-035). Dados e helpers compartilhados ficam em arquivos `_`-prefixados (`_shared.nix`, `_models.nix`) e assets comuns em `modules/dev/ai/assets/shared/`.
* **Porquê:** elimina deriva entre o catálogo de modelos do `llama-cpp` e do Zed (`_models.nix`), gerencia as skills por IDs estáveis com fontes upstream pinadas via `agent-skills-nix` (`skills.nix` + pins do `tack`: addyosmani, obra/superpowers, ponytail, caveman, anthropics, vercel, affaan-m/ECC, trailofbits, mattpocock, google-gemini, stop-slop, humanizer) e apenas 4 skills compostas locais em `modules/dev/ai/skills/`, mantém subagents read-only (4 globais + 2 de catálogo no Antigravity; 7 no OpenCode e 5 no Claude Code), usa `programs.antigravity-cli` para contexto/MCP e centraliza MCP em `_mcp.nix` e segurança em `tool-guard.py`.
* **Evidência:** `modules/dev/ai/{_models,_shared,_mcp,antigravity,claude,llama-cpp,mcp,memory,opencode,open-webui,packages,skills,zed}.nix`, `modules/dev/ai/assets/{antigravity,claude,opencode,shared}/`, `modules/dev/ai/skills/`; settings do OpenCode em `assets/opencode/settings.json` + `oh-my-opencode-slim.json` gerado no Nix; `programs.claude-code` com `enableMcpIntegration = true`; `programs.opencode` com `settings.mcp.servers` V2 (`enableMcpIntegration = false`); `programs.antigravity-cli` com `enableMcpIntegration = true`.
* **Como respeitar:** adicionar/editar modelos locais apenas em `modules/dev/ai/_models.nix` (o provider `llamacpp` do OpenCode é derivado dele em `opencode.nix`); skills upstream entram como inputs `--fetch` no `tack` e seleção em `skills.nix`; skills sem upstream canônico ficam em `modules/dev/ai/skills/`; regras/guard em `assets/shared/`; servidores MCP apenas em `_mcp.nix`; settings estáveis do OpenCode em `assets/opencode/settings.json`.

## ADR-041 · OpenZFS no `omega` para compressão `zstd`

* **Decisão:** `hosts/omega/disk-config.nix` troca o root ext4 por Disko com OpenZFS (`zroot` em `/dev/sda2`, ESP 512M em `/dev/sda1`): datasets `root` (`/`), `nix` (`/nix`), `var` (`/var`) e `postgresql` (`/var/lib/postgresql`, `recordsize=16K`), com `compression=zstd`, `atime=off`, `xattr=sa`, `acltype=posixacl`, `dnodesize=auto`, `ashift=12`, `cachefile=none`. `hosts/omega/zfs.nix` habilita `boot.supportedFilesystems = [ "zfs" ]`, ARC 1–4 GiB, `autoScrub`, `trim` e `networking.hostId` via `mkForce` (o perfil `server`/srvos define `null`); `nix.optimise` sai do omega.
* **Porquê:** compressão transparente (`zstd`) para reduzir o uso do disco de 196 GiB da VPS, que estava em 69 % (128 GiB), com checksums e snapshots manuais como bônus. A VPS tem 23 GiB de RAM (19 GiB livres), então um ARC de até 4 GiB não compete com os serviços; o disco virtual reporta `discard`/`ensure` TRIM.
* **Evidência:** `hosts/omega/disk-config.nix`, `hosts/omega/zfs.nix`, `hosts/omega/default.nix`; avaliação do kernel `6.18.68` com `zfs 2.4.5`; `lsblk -D` no omega (`DISC-GRAN` 32K, `DISC-MAX` 2G); `zfs`/`disko` com `mode="zfs"` e `zfs_fs` datasets.
* **Como respeitar:** o pool do omega é `zroot` (o Alfa usa `zpool`), então não copie caminhos de dataset entre hosts. O dataset do PostgreSQL fica em `zroot/postgresql` (filho direto do pool) para não criar um dataset intermediário `zroot/var/lib` que montaria sobre `/var/lib` e esconderia o conteúdo de `zroot/var`. `forceImportRoot` fica `true` só durante a instalação via disko/nixos-anywhere (pool criado com outro hostid); após o pool registrar `hostid` `ec1e3fc6`, fica `false` (proteção contra import acidental). O Restic continua sendo o backup; snapshots automáticos seguem desligados. Mantenha `nix.optimise` desligado no omega (ZFS CoW).

## ADR-042 · `systemd-resolved` sem stub listener no `omega`

* **Decisão:** `hosts/omega/default.nix` define `services.resolved.settings.Resolve.DNSStubListener = "no"` e aponta `/etc/resolv.conf` para `/run/systemd/resolve/resolv.conf`; o `resolved` continua ativo para split-DNS via D-Bus/NSS, mas não escuta em `127.0.0.53:53`/`127.0.0.54:53`.
* **Porquê:** com o systemd/Podman atuais, o stub do `resolved` impede o `dns-server` (Technitium) de publicar `:53/udp` e `:53/tcp` no host (`Address already in use`); sem DNS o NetBird não sobe e derruba a malha. O encaminhamento direto em `/etc/resolv.conf` usa os upstreams configurados (`172.30.0.53`), enquanto o NSS `resolve` mantém o split-DNS.
* **Evidência:** `hosts/omega/default.nix`; antes do ajuste, `ss -ltnup` mostrava `systemd-resolve` em `127.0.0.53/54:53` e `dns-server` falhava com `cannot bind udp port :53`; com `DNSStubListener=no`, `dns-server` ficou ativo, `netbird-server` subiu e `wt0` voltou (`100.104.151.223`).
* **Como respeitar:** não reative o stub listener no omega enquanto o Technitium publicar a porta 53 no host; se `resolved` for desligado, manter `nameservers = [ "172.30.0.53" ]` e o bootstrap fallback.

## ADR-043 · OxiCloud substitui o WebDAV no `omega`

* **Decisão:** `hosts/omega/services/oxicloud.nix` habilita o OxiCloud (pacote `pkgs.oxicloud` do nixpkgs, que embute a SPA e aponta `OXICLOUD_FFMPEG_PATH` para o `ffmpeg-headless`) como serviço systemd nativo em `127.0.0.1:8086`, com storage em `/var/lib/oxicloud/storage`, `OXICLOUD_CHUNK_DIR=/var/lib/oxicloud/storage/.uploads`, `OXICLOUD_TEMP_DIR=/var/lib/oxicloud/tmp`, `OXICLOUD_BASE_URL=https://cloud.${domain}`, `OXICLOUD_COOKIE_SECURE=true`, `OXICLOUD_TRUST_PROXY_CIDR=127.0.0.1/32,::1/128`, `OXICLOUD_DPOP_MODE=opportunistic`, `OXICLOUD_AUTH_METHODS=password` (sem SMTP), `OXICLOUD_DISABLE_REGISTRATION=true`, `OXICLOUD_ALLOW_EXTERNAL_USERS=false`, `OXICLOUD_EXPOSE_SYSTEM_USERS=false`, `OXICLOUD_DEFAULT_LOCALE=pt`, `OXICLOUD_ENABLE_{WEBDAV,CALDAV,CARDDAV,NEXTCLOUD}=true`, quotas `0` (ilimitadas), pool PostgreSQL ajustado (`16/2`, manutenção `4/1`), métricas Prometheus em `127.0.0.1:9186` (raspadas pelo VictoriaMetrics), logs no dashboard `databases-apps`, webhook de consistência para o `ntfy` local (`inconsistent`), `MIMALLOC_PURGE_DELAY=0` e `MIMALLOC_ALLOW_LARGE_OS_PAGES=0`. O banco `oxicloud` vive no PostgreSQL local com role homônima e peer auth no socket (`postgresql:///oxicloud?host=/run/postgresql`, via `ensureDatabases`/`ensureUsers`), sem senha no Nix; as extensões `pg_trgm` e `ltree` já vêm no pacote PostgreSQL. O `hosts/omega/services/webdav.nix` (hacdias/webdav em `:8093` e `/srv/webdav`) foi removido; a entrada `oxicloud` do `_catalog.nix` usa ``Host(`cloud.${domain}`) || Host(`webdav.${domain}`) || Host(`dav.${domain}`)``, `compress = false`, `rateLimit = false` e health `/ready`; o router `oxicloud-legacy-web` redireciona acessos não-DAV nos aliases `webdav.*`/`dav.*` para `https://cloud.${domain}`. O Fail2ban `traefik-auth` ignora `401` nos prefixos DAV (mantendo ban em `429`). O Restic cobre `/var/lib/oxicloud` e o dump `/var/backup/oxicloud/oxicloud.sql` (excluindo `tmp` e `.uploads`).
* **Porquê:** OxiCloud substitui o WebDAV simples com UI web, compartilhamentos, lixeira, CalDAV/CardDAV e compatibilidade Nextcloud (`/remote.php/dav/`, Login Flow v2, uploads em chunks e `X-OC-Mtime`) no mesmo processo; `/srv/webdav` estava vazio (`1,0K`). O módulo Nix upstream lê segredos com `builtins.readFile` para o `/nix/store` e usa `/etc/oxicloud` mutável, então o serviço foi definido aqui; peer auth no socket dispensa senha de banco e o JWT é gerado e persistido pelo próprio OxiCloud em `<storage>/.jwt_secret`. `compress = false` preserva respostas parciais/ranges do WebDAV; `rateLimit = false` evita `429` no burst de sync DAV/chunks/miniaturas (o OxiCloud já aplica rate-limit próprio). O redirecionamento de UI evita mismatch de cookies/DPoP fora de `OXICLOUD_BASE_URL`, e o `ignoreregex` no Fail2ban evita auto-ban de clientes RFC que sondam sem auth antes de receber o desafio `401`. Syncthing não foi trocado: OxiCloud ainda não tem cliente desktop de sincronização e não cobre o sync P2P Alfa↔omega; Karakeep, Vaultwarden, Miniflux, Forgejo e Backrest não têm equivalente no OxiCloud.
* **Evidência:** `nix eval .#nixosConfigurations.omega.config.systemd.services.oxicloud.environment.OXICLOUD_STORAGE_PATH` e rota `oxicloud` do Traefik; `nix flake check --no-build --all-systems` rc=0; `nix build .#nixosConfigurations.omega.config.system.build.toplevel --dry-run --no-link` rc=0; `curl https://cloud.darkgui.com.br/ready` e `/status.php` após o deploy.
* **Como respeitar:** clientes WebDAV/CalDAV/CardDAV/Nextcloud usam `/webdav/`, `/caldav/`, `/carddav/` ou `/remote.php/dav/` com Basic Auth por **app password** (não a senha de login; username `admin`); o hostname pode continuar `webdav.*`/`dav.*` apenas para rotas DAV. Não use `addPrefix = "/webdav"` na raiz dos aliases (o OxiCloud emite `<D:href>/webdav/...</D:href>` fixo e exige `/webdav/` em `Destination:`). Não volte a colocar senha de banco em `environment` nem `builtins.readFile` de segredo em Nix; se precisar fixar o JWT, use `sops.templates`. A chave `webdav/password` ficou órfã em `secrets/omega.yaml` (sem declaração no Nix). Restore exige as extensões `pg_trgm`/`ltree` disponíveis no PostgreSQL.

## ADR-044 · OpenCode 2 com contexto adaptativo, revisão de plano e browser via Playwright MCP

* **Decisão:** `assets/opencode/settings.json` passa a carregar os plugins `@tarquinen/opencode-dcp@3.2.2` (DCP, compressão/limpeza de contexto sob demanda) e `@plannotator/opencode@0.29.52` (`workflow = "plan-agent"`, `planningAgents = [ "plan" "orchestrator" ]`, revisão anotada de planos no browser). O SSOT `modules/dev/ai/_mcp.nix` ganha o servidor `playwright` (`pkgs.playwright-mcp`, `--headless`), herdado por OpenCode (V2, `protocol = "legacy"`), Antigravity, Claude Code e Zed via `programs.mcp`. Em `modules/dev/ai/skills.nix`, a fonte `superpowers` habilita também `dispatching-parallel-agents`, `finishing-a-development-branch`, `receiving-code-review`, `requesting-code-review`, `subagent-driven-development` e `verification-before-completion`.
* **Porquê:** o `compaction` do OpenCode só age no limite da janela e resume a sessão inteira; o DCP deixa o modelo comprimir trechos concluídos e deduplicar/limpar tool outputs (histórico preservado, substituição só no request). O Plannotator encaixa no fluxo `/plan` + `code-reviewer` com anotação estruturada antes de implementar. Para browser, `playwright-mcp` do nixpkgs é empacotado com `playwright-test`/`playwright-driver` no mesmo pin; empacotar `@playwright/cli` exigiria alpha do Playwright fora do pin e browsers divergentes.
* **Evidência:** `modules/dev/ai/assets/opencode/settings.json`, `modules/dev/ai/_mcp.nix`, `modules/dev/ai/skills.nix`, `assets/{opencode,antigravity}/AGENTS.md`; `nix eval .#nixosConfigurations.Alfa.pkgs.playwright-mcp.version` → `0.0.84`; validação em `just check`.
* **Como respeitar:** plugins do OpenCode ficam pinados por versão exata em `settings.json` (o spec pinado também impede o `autoUpdate` do DCP); MCP novo entra só em `_mcp.nix`; skills Superpowers novas exigem entrada na regex da fonte e na lista `enable` de `skills.nix`. Descrições curtas (`systematic-debugging`, `test-driven-development`, `writing-plans`, `webapp-testing-playwright`) ficam cobertas pela tabela de gatilhos por domínio nos dois `AGENTS.md` — não use `transform` do `agent-skills-nix` para reescrever frontmatter, pois isso força IFD e quebra `nix flake check` com `allow-import-from-derivation` desligado.

## ADR-045 · Higiene de contexto, MCP e skills no OpenCode/Antigravity

* **Decisão:** no OpenCode, `permissions` nega `playwright_*` globalmente e libera só em `designer`, `explorer` (`settings.json`) e `ui-qa-auditor` (frontmatter); `settings.json` ganha `references` para `/etc/nixos` e `/etc/nixos/ai/brain`, `worktree.directory` em `~/.local/share/opencode/worktrees` e `external_directory` allow `/etc/nixos/*`. `dcp.jsonc` gerenciado pelo HM usa `pruneNotification: minimal`, `autoUpdate: false` e limites percentuais `30%`/`60%`. O `oh-my-opencode-slim.json` mantém `disabled_mcps = [ "gh_grep" ]` (o slim empacota `context7`/`gh_grep`; listar `context7` filtrava o MCP do host) e `designer` passa a ver `react-best-practices`. `skills.nix` remove o filtro morto `mcp-builder` e habilita `react-best-practices`; allowlists dos agentes ganham `verification-before-completion` (`test-verifier`) e `spec-to-code-compliance` (`code-reviewer`). No Antigravity, novo subagent `nix-reviewer` (`inheritMcp: true`) e a activation `antigravityMcpAllow` adiciona `mcp(context7/*)` e `mcp(nixos/*)` aos grants salvos via `jq`.
* **Porquê:** reduz superfície/contexto do Playwright mantendo-o nos agentes de UI; evita que `disabled_mcps` esconda `context7` dos agentes do slim; evita substituir a lista salva de `globalPermissionGrants.allow` (o modo `mutableSettings` do HM substituiria a lista inteira ao declarar `permissions.allow`); e elimina skills/fontes mortas e lacunas de allowlist.
* **Evidência:** `modules/dev/ai/{skills,opencode,antigravity}.nix`, `modules/dev/ai/_mcp.nix`, `modules/dev/ai/assets/opencode/{settings,oh-my-opencode-slim}.json`, `assets/opencode/dcp.jsonc`, `assets/{opencode,antigravity}/agents/`, `assets/{opencode,antigravity}/AGENTS.md`.
* **Como respeitar:** Playwright só para agentes de UI (`designer`, `explorer`, `ui-qa-auditor`); DCP usa percentuais para acompanhar qualquer modelo; MCP novo continua em `_mcp.nix`; `disabled_mcps` do slim só para MCPs embutidos (`gh_grep`); não declarar `programs.antigravity-cli.permissions.allow` em modo mutável sem reproduzir a lista salva. Plannotator/Obsidian e `agentTool` ficam no `~/.plannotator/config.json` mutável do app (integração Obsidian é só pela UI).

## ADR-046 · iets como evaluator rápido no `dev-tools` (sem substituir o `nix`)

* **Decisão:** `numtide/iets` é pinado no `tack` (seguindo `nixpkgs`) e instalado como binário avulso em `modules/system/dev-tools.nix` (sistema do Alfa) e no `devShells.default` (`modules/flake/tooling.nix`). O modo classic (`iets.classic.enable`, que troca `nix.package`) e o módulo NixOS do iets **não** são habilitados agora; `iets` é usado explicitamente (`iets eval`, `iets build --dry-run`, `iets diff --closure`, `iets eval-jobs`).
* **Porquê:** o evaluator do iets mantém cache de inputs/IR/tracing em `~/.cache/iets` e paraleliza workers; no Alfa, `nix eval` do `drvPath` paga re-fetch de input Git não travado (`hermir`) e leva ~75 s, enquanto `iets eval` levou ~6 s frio e ~0,08 s morno; `iets build --dry-run` no toplevel do Alfa levou ~30 s contra ~82 s do `nix build --dry-run`. No omega, `iets eval` ficou em ~0,02 s morno contra ~6,3 s do Lix. Evitar o modo classic mantém o `nix.package`/Lix intactos (fallbacks e `nixos-rebuild` ainda passam pelo `nix` real); instalar só no `dev-tools` respeita a regra de a VPS não carregar tooling de desenvolvimento.
* **Evidência:** `.tack/pins.toml` (`[inputs.iets]`, `follows.nixpkgs`), `.tack/pins.lock.json` (`0e8784f`, iets 0.5.1), `modules/system/dev-tools.nix`, `modules/flake/tooling.nix`; medições de 2026-12-27 com `iets 0.5.1` no Alfa (x86_64) e no omega (aarch64, remote-build sem impacto).
* **Como respeitar:** não trocar `nix.package` pelo modo classic sem antes validar `nh os switch`, `deploy-rs` e os scripts de ativação no Alfa; o cache do iets é por usuário (`~/.cache/iets`) e não é limpo pelo `nh`/`nix-collect-garbage`. Use `iets` para avaliação iterativa e mantenha `nix` como fonte de verdade para `nix flake check` (fallback do classic não cobre esse subcomando).

## ADR-047 · disko-zfs no Alfa para tuning declarativo do `zpool`

* **Decisão:** pin `numtide/disko-zfs` (`follows` de `nixpkgs`, `flake-parts` e `disko`); `hosts/alfa/hardware/storage.nix` importa `inputs.disko-zfs.nixosModules.default`, liga `disko.zfs.enable` e declara só o dataset raiz `zpool` com `mountpoint=none`, `compression=zstd`, `atime=off`, `xattr=sa`, `dnodesize=auto` e `acltype=posix`. `ignoredDatasets = [ "zpool/*" ]` mantém os filhos (inclusive os datasets dinâmicos do Docker) fora do plano; `ignoredProperties = [ "nixos:*" ]` preserva propriedades do módulo ZFS do NixOS (ex.: `nixos:shutdown-time`). O serviço manual `zfs-dataset-tuning` foi removido. Por enquanto só no Alfa; o omega fica para depois de validar o switch.
* **Porquê:** troca um script shell imperativo por convergência declarativa idempotente, com `plan` no `dry-activate` e `apply` no boot/switch. Filhos herdam as propriedades do raiz e não são tocados; `acltype=posix` evita reaplicar `posixacl` a cada ativação porque o OpenZFS normaliza o valor para `posix`. O `disko-zfs` faz `inherit` de propriedades locais não declaradas em datasets declarados, por isso `nixos:*` precisa de ignore explícito.
* **Evidência:** `.tack/pins.toml` (`[inputs.disko-zfs]`), `.tack/pins.lock.json` (`88ee524`, 0.1.0), `hosts/alfa/hardware/storage.nix`; `disko-zfs plan` contra o `zpool` real (spec gerada da config do Alfa) retornou zero comandos aditivos e zero destrutivos; `disko-zfs show` confirmou as propriedades locais. Validação: `nix fmt`, `statix`, `deadnix`, `nix flake check --no-build --all-systems` e dry-build dos hosts.
* **Como respeitar:** ao declarar um dataset filho, tire-o de `ignoredDatasets` e declare/ignore todas as propriedades locais que ele já tem (senão o disko-zfs executa `zfs inherit`); nunca copie caminhos de dataset entre `zpool` (Alfa) e `zroot` (omega). No omega, habilitar também traz automaticamente os datasets do `disko.devices`; validar com `disko-zfs plan` antes de aplicar.

## ADR-048 · NetBird declarativo: config no Nix, segredos por env, MCP e proxy endurecido

* **Decisão:** o `netbird-server` do `omega` (imagem combined `:latest`) passa a montar um `config.yaml` gerado por `pkgs.formats.yaml` em `hosts/omega/services/netbird.nix` (sem `authSecret`/`store.encryptionKey`), com `disableAnonymousMetrics = true`, `reverseProxy.trustedHTTPProxies = [ "172.30.0.0/24" ]` e retenção de access logs de 7 dias. Os segredos `netbird/auth_secret`, `netbird/store_encryption_key`, `netbird/crowdsec_bouncer_key` e `netbird/mcp_oauth_key` vão para `secrets/omega.yaml` e para `netbird-server.env`/`netbird-proxy.env` via `sops.templates`, usando `NB_AUTH_SECRET`, `NB_STORE_ENCRYPTION_KEY` e `NB_MCP_OAUTH_KEY` (suportados a partir da v0.83). O `netbird-proxy` escuta métricas em `:8080` (rede `netbird`), roda rate limiting em `observe` inicial, exige subdomínio, usa P2P em UDP `51830` (`NB_PROXY_WG_PORT`/`NB_PROXY_EXTERNAL_IP_MAP`) e integra o CrowdSec nativo do host via `crowdsec-netbird` socket-proxyd em `172.30.0.1:8085` (firewall só `podman*`). O MCP do NetBird fica ligado (`NB_MCP_ENABLED=true`) com OAuth do IdP embutido, discovery `/.well-known` roteado pelo Traefik e registrado em `modules/dev/ai/_mcp.nix`. Clientes NixOS usam ML-KEM em modo permissive. Traefik continua sendo o ingress do catálogo; o proxy NetBird é complementar (exige Traefik para TLS passthrough em self-hosted e está em beta). `server.peerAuth` fica para quando NetBird v1.0.0+ estiver disponível em todos os clientes.
* **Porquê:** elimina o `config.yaml` mutável gerado por `getting-started.sh` com segredos em texto puro, mantém os segredos só no sops, aplica as recomendações atuais do upstream (metrics/health, rate limit em observe, CrowdSec, MCP com chave OAuth dedicada e ML-KEM) e preserva o catálogo declarativo do Traefik. Migrar o catálogo para o proxy NetBird trocaria routers/middlewares versionados por configuração imperativa no banco do Management, sem remover o Traefik.
* **Evidência:** `hosts/omega/services/netbird.nix`, `hosts/omega/services/crowdsec.nix`, `hosts/omega/services/traefik.nix`, `hosts/omega/services/observability.nix`, `hosts/omega/firewall.nix`, `modules/system/network.nix`, `modules/dev/ai/_mcp.nix`; docs NetBird self-hosted (configuration-files, mcp-server, reverse proxy, rate limiting, CrowdSec) e client (ML-KEM). Verificação pós-deploy nos logs do `netbird-server` (`taken from NB_AUTH_SECRET`/`NB_STORE_ENCRYPTION_KEY`) e nos endpoints `/api/mcp`, `:9090/metrics` e `:8080/metrics`.
* **Como respeitar:** nunca alterar `netbird/store_encryption_key` (quebra a leitura do store SQLite); nunca versionar valores de segredo fora do sops; manter `config.yaml` gerado pelo Nix (o arquivo antigo em `/var/lib/netbird/config.yaml` foi removido); não remover o Traefik achando que o proxy NetBird o substitui; `server.peerAuth.required` só depois de todos os clientes em v1.0.0+ e removendo `authSecret`.

## Padrões de código

### Módulo dendritic (arquivo novo em `modules/` ou `hosts/`)

```nix
{ config, inputs, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.exemplo =
    { config, pkgs, ... }:
    {
      imports = [ inputs.algum-input.nixosModules.default ];
      users.users.${config.host.user}.extraGroups = [ "video" ];
      networking.hosts.${inventory.netbirdIps.omega} = [ "omega" ];
    };
  flake.modules.homeManager.exemplo =
    { osConfig, ... }:
    {
      home.sessionVariables.MONITOR = osConfig.host.monitor.name;
    };
}
```

### Opção customizada

```nix
options.services.infraAlerts.topic = lib.mkOption {
  type = lib.types.str;
  default = "infra-alerts";
  description = "Tópico do ntfy onde os alertas críticos são publicados."; # PT-BR
};
```

Preferir `lib.mkOption`/`lib.types` + `deferredModule` para features compostas. `lib.mkForce` só com justificativa em comentário (ex.: `lib.mkForce` no kernel da especialização `eac`).

### Pacote local

1. `pkgs/<nome>.nix` recebendo apenas dependências explícitas (`callPackage`); preferir `writeShellApplication` para scripts.
2. Nada a registrar: `modules/flake/packages.nix` usa `lib.packagesFromDirectoryRecursive` e expõe `pkgs.<nome>` e `.#packages.<system>.<nome>`.

### Segregação de camadas

| Camada | Pode | Não pode |
| :--- | :--- | :--- |
| `flake.modules.nixos.<feature>` | opções de sistema, serviços, kernel | `home.*`, configurar usuário |
| `flake.modules.homeManager.<feature>` | pacotes/arquivos do usuário | `nixpkgs.config`, `nixpkgs.overlays`, serviços de sistema |
| `hosts/<host>/` | hardware, serviços exclusivos do host | acoplar lógica de outro host |
| `pkgs/` | derivações puras | módulos `flake-parts` |

### Comentários e commits

Comentários em PT-BR focados no **porquê** (workaround, constraint de hardware). Commits: `<tipo>(<escopo>): <imperativo>`; sem `--no-verify`, `--amend` publicado ou `rebase` sem pedido.

---

## ADR-044 · Reformulação geral: poda de inputs, consolidação Dendritic e hardening do `omega` (2026-12-27)

* **Decisão:**
  - **Inputs & meta-infra:** removidos 16 pins do `tack` (`mangowm`, `nix-topology`, `claude-plugins-official`, `llm-agents`, `disko-zfs`, `nix-flatpak`, `linuxtoys`, `iets`, `srvos`, `ncro` — posteriormente reativado pela revisão da [[#ADR-021]] — e 6 fontes de skills de 1 skill); `graphify-nix` e `immich.nix` removidos; `base16` mantido `frozen` (bug confirmado do resolver do `tack`). `devShells.default` agora herda `config.flake.overlays.default`.
  - **Consolidação Dendritic:** features do `Alfa` reduzidas de ~45 para ~25 (`modules/system/base.nix` unificado, `modules/desktop/core/`, `modules/dev/default.nix`, `modules/gaming/default.nix`, apenas sessões `umbriel`, `niri` e `kde`; dados exclusivos do `Alfa` movidos para `hosts/alfa/`).
  - **Hardening do `omega`:** `forgejo-runner` sem socket rootful do Podman (apenas `nixos:host`); `karakeep` com `DISABLE_SIGNUPS=true` e `HOSTNAME=127.0.0.1`; `services.resolved.dnsDelegates` mantendo DNS público resiliente + split-horizon `~darkgui.com.br`; `forward-filter` protegendo `172.30.0.0/24` e `fd00:172:30::/64` (exceto `172.30.0.2:3478/udp`); `dns-server` preso em `${omegaNetbirdIp}:53` com `dropCapabilities=["ALL"]` + `NET_BIND_SERVICE` e `curl -K -` com escape de senha; `ntfy` e `victorialogs` em `127.0.0.1` + `systemd-socket-proxyd` (`DynamicUser`, `FreeBind`) na `wt0`; `darkgui-site` migrado para serviço systemd nativo endurecido; `services.netbird.clients.default` com `hardened = true` e estado isolado em `/var/lib/netbird-client` no `omega` (migrado por `netbird-client-migrate.service`); jobs `cloud-backup` rodando como `root` para não dar `rclone-backup` a daemons públicos; `nixos` com login `bash`.
  - **Higiene do `Alfa`:** `open-webui` sem `--network=host` (`127.0.0.1:3080:8080` + firewall `docker0:11434`); `gnome-keyring` único (NixOS); `umbriel/rules.nix` sem blur global nem launchers fullscreen; `autoclicker`/`ydotoold` removidos; `kitty` com `listen_on unix:@kitty`; tuning saneado (`swappiness=20`, `max_map_count=1048576`, `DefaultTimeoutStopSec=30s`, sem `vm.dirty_*`, `rtprio=95`, `min-quantum=64`, sem `GSK_RENDERER=ngl`/`ANV_SYS_MEM_LIMIT`); `watchdog.nix` resolvendo `id -u gui` em runtime; `sbctl-backup.timer` semanal cifrado com `age`.
* **Evidência:** commits `021ce05..237b994`, revisão `nix-reviewer`, `nix flake check --no-build --all-systems`, dry-builds de `Alfa` e `omega` e `nix eval` anti-lockout.
