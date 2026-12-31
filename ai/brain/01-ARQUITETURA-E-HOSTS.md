# 01 · Arquitetura e Hosts

Voltar ao [[00-INDEX]]. Decisões → [[02-MODULOS-E-DECISOES]]. Armadilhas → [[03-BUGS-E-WORKAROUNDS]].

## Topologia

```mermaid
flowchart LR
  subgraph Mesh["Malha NetBird (wt0 · 100.64.0.0/10)"]
    Alfa["Alfa · 100.104.157.198\nworkstation x86_64"]
    Omega["omega · 100.104.151.223\nVPS ARM64"]
  end

  Alfa -->|"Immich :2283 · Beszel agent :45876\nllama.cpp :11434 · Punktfunk :9777"| Omega
  Omega -->|"HTTPS públicas (Traefik 80/443)\nDNS 53 · Atty :8889 · Syncthing :8384"| Alfa
  Net["Internet"] -->|"22, 80, 443, 222/tcp · 3478, 51830/udp"| Omega
  Alfa -.->|"nh os switch (local)"| Alfa
  Omega -.->|"deploy-rs (remoteBuild aarch64)"| Omega
```

`omega` hospeda o **coordenador NetBird** (`netbird-server`, `.2`, config YAML gerada pelo Nix e segredos por env via sops), o **dashboard** (`.3`) e o **reverse proxy** (`.5`, P2P em UDP 51830, CrowdSec/rate-limit e métricas em `:8080`). O MCP roda em `https://netbird.darkgui.com.br/api/mcp` com OAuth do IdP embutido e está registrado no SSOT de MCPs da IA (`modules/dev/ai/_mcp.nix`). Se a malha cair, o acesso de emergência é o SSH público na `22/tcp` (ver [[02-MODULOS-E-DECISOES]] ADR-007). Traefik continua sendo o ingress do catálogo (`*.darkgui.com.br`); o proxy NetBird é complementar (ADR-048).

## Fluxo de composição de módulos

`flake.nix` avalia `import ./.tack` (pins em `.tack/pins.toml`) → `flake-parts.mkFlake` importa `./modules` e `./hosts` via `import-tree` → `modules/flake/hosts.nix` materializa cada `hosts.<nome>`:

1. **Opção `hosts.<nome>`** (submodule em `modules/flake/hosts.nix`): `system`, `homeUser`, `desktop`, `monitor{name,width,height,refresh,mode}`, `modules`, `homeModules`, `feature`, `deploy{...}`.
2. Features: cada arquivo registra `flake.modules.nixos.<nome>` / `flake.modules.homeManager.<nome>` (ADR-024, ADR-033). Não existe camada intermediária de bundles (ADR-025).
3. `nixosSystem` **sem `specialArgs`** (ADR-034): identidade em `config.host.{name,user,desktop,monitor}`; módulos: overlays → `sops-nix` → `nix-topology` → features de `modules` (na ordem declarada) → `flake.modules.nixos.<hostname>`.
4. Com `homeUser != null`: `home-manager.nixosModules.home-manager` (`useGlobalPkgs`, `useUserPackages`) com as features de `flake.modules.homeManager` (leem o host via `osConfig.host`).
5. `deploy.nodes.<host>` é montado a partir de `hosts.<h>.deploy`; `hydraJobs` expõe `nixos-<host>` e `home-<host>-<user>`.

Consequências práticas:
- Não existe mais `common.*`/`roles.*`/bundles: o perfil é a lista `modules` do próprio host.
- Arquivos `_`-prefixados ficam fora do auto-import e são reservados a dados (`hosts/omega/services/_catalog.nix`).
- O compositor ativo é a entrada `desktop-<wm>` em `modules`; `config.host.desktop` é só informativo.

## `inventory` (fonte única de rede/chaves)

`modules/flake/inventory.nix`: `domain = "darkgui.com.br"`, `omegaPublicIp`, `netbirdCidr = "100.64.0.0/10"`, `netbirdIps.{omega,alfa}`, `sshKeys` (nomes: `darkgui`, `phone`, `admin`, `gui_alfa`, `omega_root`), `authorizedKeys.{all,workstation,server}`, `beszelKey`, `ageKeys` (5 chaves públicas).
Nunca duplicar IPs/domínio em módulos: use `inventory.*` (o grafo mostra os consumidores como `reads_option`).

## Alfa — workstation

| Domínio | Detalhe |
| :--- | :--- |
| Plataforma | `x86_64-linux`, `hostName = "Alfa"`, `hostId = "8425e349"`, `binfmt.emulatedSystems = [ aarch64-linux ]` |
| CPU/RAM | Ryzen 5 5500 (6C/12T), 32 GB, ZRAM 40 % (`zstd`), `vm.swappiness = 150` |
| GPU | Intel Arc B570 (Battlemage G21) — driver `xe`, Early KMS (`initrd.kernelModules = [ "xe" ]`), `xe.enable_dsb=0`, `chaotic.mesa-git`, VA-API `iHD`, LACT, OpenCL (`intel-compute-runtime`) |
| Kernel | `linuxPackages_cachyos`; `tcp_bbr`, `ntsync`; blacklist `iTCO_wdt`, `sp5100_tco`; `amd_pstate=active`, `zswap.enabled=0` |
| Boot | `systemd-boot` (6 gerações) com `sbctl sign` no `extraInstallCommands` (chaves em `/var/lib/sbctl`); especialização `eac`; o input `lanzaboote` foi removido |
| FS | OpenZFS (`zfs_cachyos`): `zpool/root`, `zpool/nix`, `zpool/var`, `zpool/home`; `/boot` vfat |
| ZFS ops | ARC 1–12 GiB, **sem snapshots automáticos** (Sanoid removido), autoScrub, TRIM, ZED → `config.services.infraAlerts`, backup semanal cifrado de `/var/lib/sbctl` (`sbctl-backup.timer`) |
| Scheduler | `scx-loader` com `scx_lavd` (modo `Auto`); `ananicy` desligado de propósito |
| Desktop | `desktop = "umbriel"` (default), Noctalia Shell + `noctalia-greeter`, Luciole (FM padrão via `xdg.mimeApps`), Stylix, PipeWire; perfis alternativos: hyprland, niri, mango, kde, gnome, cosmic |
| Noctalia ↔ IPC | Toda integração usa `noctalia msg <cmd>`; os keybinds vivem no compositor (`modules/desktop/sessions/umbriel/keybinds.nix`, `niri/keybinds.nix`). Painéis válidos: `launcher`, `session`, `clipboard`, `wallpaper`, `control-center`, `polkit`, plugin `<author/plugin:entry>`. Emoji/calculadora são **providers do launcher** (`panel-toggle launcher "/emo"`), não painéis. Não existe `noctalia msg screenshot`: use `screenshot-region`/`screenshot-fullscreen`/`screenshot-window`/`screenshot-annotate`. |
| Docker | `storageDriver = "overlay2"` (OpenZFS ≥ 2.2), `bindsTo = [ zfs-mount.service ]`; `open-webui` em `:latest` atualizado às 04:00 por `docker-update-open-webui.timer` |
| VMs | `libvirtd` (QEMU sem root, swtpm), Waydroid, winboat |
| IA local | `services.llama-cpp` (Vulkan, `127.0.0.1:8080`, preset multi-modelo em `/var/lib/llama-cpp/models`) + socket `llama-cpp-netbird` em `100.104.157.198:11434` + Open-WebUI (container, `127.0.0.1:3080`, RAG via SearXNG do omega) |
| Fotos | Immich **desativado temporariamente** em `hosts/alfa/services/immich.nix` |
| Streaming | **Punktfunk** (`modules/gaming/punktfunk.nix`): host user `gui` nos grupos `punktfunk`/`input`; `desktopSession = true`, `gamescopeHdr = false` (Umbriel é SDR; gamescope stock 8-bit); `openFirewall = true` (LAN + `wt0`): QUIC/mDNS `UDP 9777/5353`, mgmt API `TCP 47990`, console `TCP 47992/47993`; console só responde LAN/VPN e pareamento é obrigatório; plugin runner em sandbox `bwrap`/`passt`; codifica em HEVC/VA-API 10-bit (AV1 Vulkan indisponível no probe). |
| Métricas | Beszel agent em `100.104.157.198:45876` (GPU `intel_sysfs`, SMART); `observability` (exporters `node :9100`, `systemd :9558`, `wireguard :9586`, `zfs :9134` + proxy `ncro-netbird :8081` na `wt0` + Alloy → VictoriaLogs) |
| Cache Nix | `ncro` em `127.0.0.1:8081` (substituter único via socket systemd, 11 provedores + `fallback_cache`; `mesh` desligado) |
| Build Nix | `nix-daemon` com `TMPDIR=/var/tmp` (o `/tmp` é tmpfs 50 %) |
| Usuário | `gui`: `wheel`, `docker`, `libvirtd`, `video`, `render`, `audio`, `gamemode`, `agents`, `i2c`, `networkmanager`, `input`, `punktfunk`; `linger = true` |

## omega — VPS headless

| Domínio | Detalhe |
| :--- | :--- |
| Plataforma | `aarch64-linux`, `hostName = "omega"`, **sem Home Manager** (`homeUser = null`) |
| Boot/FS | `systemd-boot` (10 gerações), Disko em `/dev/sda` com OpenZFS (`zroot`: `root`, `nix`, `var`, `postgresql@16K`; `compression=zstd`, `atime=off`, ARC 1–4 GiB, `autoScrub` + TRIM); `tmp.useTmpfs`; ZRAM 50 % `zstd` |
| Rede | `nameservers = [ "172.30.0.53" ]` (Technitium, sem resolver externo de terceiros) + `services.resolved.dnsDelegates.darkgui` (`~darkgui.com.br` → `172.30.0.53`), `netbird.clients.default` (`hardened = true`, `/var/lib/netbird-client`, ML-KEM permissive em `modules/system/network.nix`), `netbird.useRoutingFeatures = "server"` |
| Containers | Podman + `quadlet-nix` (sem `dockerSocket.enable`); rede `netbird` dual-stack (`172.30.0.0/24` + `fd00:172:30::/64`, `disableDns = true`); imagens de registry em `:latest` com `pull = "missing"` + `autoUpdate = "registry"` (04:00) e `dropCapabilities = [ "ALL" ]` + caps mínimas; `darkgui-site` agora é serviço systemd nativo endurecido |
| IPs fixos | `netbird-server` `.2`, `netbird-dashboard` `.3`, `netbird-proxy` `.5`, `dns-server` (Technitium) `.53` / `fd00:172:30::53` |
| Firewall | público TCP `22,80,443,222`; UDP `3478,51820,51830`; `wt0` TCP `53,2586,8384,8889,9428,22000`, UDP `53,5353,21027,22000`; `forward-filter` bloqueia acesso externo a `172.30.0.0/24`/`fd00:172:30::/64` (exceto `172.30.0.2:3478/udp`); TCP 8085 aceito só de `podman*` (CrowdSec LAPI na bridge); `allowPing = true` |
| DNS | Technitium (quadlet preso em `${omegaNetbirdIp}:53`, ADR-020/ADR-028/ADR-042, `systemd-resolved` sem stub em `:53`): recursão só para `127.0.0.0/8`, `172.30.0.0/24`, `netbirdCidr` e IPv6 local; `ipv6Mode=Enabled`; recursão nativa (sem forwarders) com `dnssecValidation=true` e Secondary ROOT Zone (RFC 8806/ZONEMD); NTP por IP (`162.159.200.1`/`.123`); blocklists HaGeZi via mirror oficial; DoH em `/dns-query` só via `wt0` |
| Usuário | `nixos` (`wheel`, `podman`, `netbird`, login `bash`); `mutableUsers = true` (senha local do `sudo-rs`) |

### Serviços do omega (via Traefik `*.darkgui.com.br`)

| Serviço | Rota | Backend | Exposição |
| :--- | :--- | :--- | :--- |
| Site pessoal | apex `darkgui.com.br` (alias `www.*`) | systemd nativo `127.0.0.1:8095` (build Nix de `inputs.darkgui-site`, dados em `/var/lib/darkgui-site`, usuário `darkgui-site`) | pública |
| Glance | `home.*` | `127.0.0.1:8091` | pública |
| Gatus | `status.*` | `127.0.0.1:3001` | pública |
| Vaultwarden | `vault.*` | `127.0.0.1:8080` | pública (`/admin` só `wt0`) |
| Forgejo | `git.*` | `127.0.0.1:3000` (SSH `:222`) | pública; espelho push no GitHub `DarkGuibrine/NixConfig` (`sync_on_commit`, chave SSH deploy) |
| Miniflux | `rss.*` | `127.0.0.1:8092` (PostgreSQL) | pública |
| Karakeep | `links.*` | `127.0.0.1:3002` (`DISABLE_SIGNUPS=true`, IA no llama.cpp do Alfa) | pública |
| OxiCloud | `cloud.*` (aliases DAV `webdav.*` e `dav.*`; UI web redireciona para `cloud.*`) | `127.0.0.1:8086` (`/var/lib/oxicloud`, PostgreSQL `oxicloud`, metrics `:9186`) | pública (WebDAV `/webdav/`, Nextcloud DAV `/remote.php/dav/`, CalDAV/CardDAV por app password; webhook `ntfy`) |
| NetBird | `netbird.*` | `.2:80` / dashboard `.3:80` / proxy `.5:8443` (TCP passthrough, SNI exclui `netbird.*`) / MCP `netbird.*/api/mcp` | pública |
| Technitium | `dns.*` | `.53:80` (DoH) / `.53:5380` (UI) | `wt0-only` |
| SearXNG | `searxng.*` | `127.0.0.1:8888` | `wt0-only` |
| Beszel | `metrics.*` | `127.0.0.1:8090` | `wt0-only` |
| Grafana | `grafana.*` | `127.0.0.1:3003` (12 dashboards + 14 regras de alerta → `ntfy`) | `wt0-only` |
| ntfy | `ntfy.*` | `127.0.0.1:2586` | `wt0-only` |
| Backrest | `backups.*` | `127.0.0.1:9898` (UI Restic) | `wt0-only` |
| Punktfunk | `punktfunk.*` | `Alfa 100.104.157.198:47992` (`wt0`, backend HTTPS autoassinado via `serversTransport`) | `wt0-only` |

Rotas, healthchecks e cards de `traefik.nix`, `gatus.nix` e `glance.nix` são gerados a partir de `hosts/omega/services/_catalog.nix`. Immich (`photos.*`) foi removido temporariamente do catálogo enquanto estiver desativado no `Alfa`.

Internos (sem Traefik): `ncro` (`127.0.0.1:8081`, substituter único via socket systemd, 4 upstreams base + scrape local no VictoriaMetrics), Atuin `:8889`, Syncthing `:8384` (GUI no IP `wt0`), CrowdSec LAPI `127.0.0.1:8085` (metrics `:6060`; ponte `172.30.0.1:8085` via `crowdsec-netbird` socket-proxyd só para `podman*`), VictoriaMetrics `127.0.0.1:8428`, VictoriaLogs `:9428` (`wt0`), Traefik metrics `127.0.0.1:8082`, ntfy metrics `127.0.0.1:9095`, OxiCloud metrics `127.0.0.1:9186`, NetBird server metrics `172.30.0.2:9090` e proxy `172.30.0.5:8080` (scrapes no VictoriaMetrics), exporters (`node :9100`, `postgres :9187`, `mysqld :9104`, `zfs :9134`, `systemd :9558`, `wireguard :9586`), Alloy (self-metrics `:12345` na `wt0`), runner Forgejo, `vault-mirror` (quadlet), `backup-failure-notify@` (template systemd → ntfy).

### DNS e isolamento

- `nftables.tables.omega-dns-isolation` (`hosts/omega/firewall.nix`) dropa DNS vindo de interfaces fora de `lo`, `wt0`, `podman*`, `netbird*` (IPv4 `.53` e IPv6 `fd00:172:30::53`, preservando `established,related`) e limpa o fwmark do NetBird em `priority mangle + 10` (depois do `netbird-mangle-prerouting`, antes do DNAT do Netavark) para preservar o IP real `100.104.x.x` do peer no Technitium.
- Containers NetBird têm `After/Requires = dns-server.service` — ordem de boot importa (ver [[03-BUGS-E-WORKAROUNDS]]).
- `dns-server` é um quadlet Podman (`hosts/omega/services/technitium.nix`) com `pull = "missing"`; a tentativa de serviço nativo foi revertida (ADR-028).

## Segredos (`sops-nix`) — nomes apenas

- Arquivos: `secrets/alfa.yaml`, `secrets/omega.yaml`, `secrets/backrest.yaml`; `defaultSopsFile` por host (`hosts/alfa/sops.nix`, `hosts/omega/sops.nix`; o hash do Backrest é referenciado por `sopsFile` próprio).
- Descriptografia no boot: exclusivamente `/etc/ssh/ssh_host_ed25519_key` (`0600 root:root`).
- `.sops.yaml` define regras para `secrets/alfa.yaml`, `secrets/omega.yaml`, `secrets/backrest.yaml` (omega + admins) e a regra padrão `secrets/[^/]+\.yaml$` (admins).
- Chaves lógicas declaradas: `admin_password_hash`, `github/tack_token`, `noctalia/storage_key` (chave do armazenamento cifrado do shell), `forgejo/{internal_token,jwt_secret,lfs_jwt_secret,runner_token}`, `technitium/admin_password`, `vault_mirror/backup_passphrase`; placeholders: `netbird/{proxy_token,auth_secret,store_encryption_key,crowdsec_bouncer_key,mcp_oauth_key}`, `searxng/secret`, `vaultwarden/{admin_token,dropbox_*}`, `vault_mirror/*`. O `netbird/store_encryption_key` é imutável: trocar invalida o SQLite do Management.
- **Nunca** ler/descriptografar `secrets/*.yaml` nem colar valores em notas, commits ou logs.

## Backups e alertas

| Rotina | Onde | Detalhe |
| :--- | :--- | :--- |
| Restic → Proton Drive | `hosts/omega/services/restic.nix` | 05:00 diário (`rclone:proton:backups-restic`, inclui `/var/lib/grafana` e `/var/lib/oxicloud` (com dump do PostgreSQL em `/var/backup/oxicloud`); exclui séries/logs de VictoriaMetrics/VictoriaLogs), `keep-daily 7`, `weekly 4`, `monthly 6`, `--group-by host`, `OnFailure` → ntfy; `OnSuccess` grava `backup_last_success_timestamp_seconds` |
| Restic check semanal | `hosts/omega/services/restic.nix` | `restic-check-proton-read.timer` domingo 06:30 (`--read-data-subset=1/7 --with-cache`), `OnFailure` → ntfy |
| Espelho Restic (2ª cópia) | `hosts/omega/services/restic.nix` + `hosts/alfa/services/backup-mirror.nix` | omega baixa `proton:backups-restic` para `/var/backups/restic-mirror` diariamente 07:30; Alfa puxa via SSH/rsync às 08:15 para `/var/backups/restic-mirror` (marcador `.mirror-ok` fresco obrigatório) |
| Segredos de host | `hosts/omega/services/backup-secrets.nix` | 03:30 diário: `/etc/ssh/ssh_host_*` + `/var/lib/rclone/rclone.conf` em `.tar.gz.age` no Proton e Dropbox (30d); `host-secrets-backup` |
| Backrest (Web UI) | `hosts/omega/services/backrest.nix` | `127.0.0.1:9898` (`https://backups.darkgui.com.br` `wt0-only`), repo `proton-backups` via config externa declarativa (`LoadCredential` do sops; UI somente-leitura para config), login `admin` com bcrypt em `secrets/backrest.yaml`; restores em `/var/lib/backrest/restores` |
| Cloud backup `.tar.gz.age` | `modules/services/cloud-backup.nix` (`services.cloudBackup.jobs.<unit>`) | Proton Drive + Dropbox, upload antes do prune remoto, erros de prune fatais, sentinela `proton:backups/_status/<job>.txt`, grupo `rclone-backup` |
| NetBird + DNS state | `hosts/omega/services/netbird.nix` | timer 04:15 → Proton Drive + Dropbox (inclui `/var/lib/netbird`, onde vive o estado do cliente e o volume de dados do servidor; a config do servidor agora é gerada no Nix) |
| Vaultwarden mirror | `hosts/omega/services/vaultwarden.nix` | quadlet `vault-mirror`, `/var/lib/vault-mirror/backups` |
| Watchdog de backups | `modules/services/alerts.nix` + `modules/services/observability.nix` + `hosts/alfa/services/watchdog.nix` | métricas textfile `backup_last_success_timestamp_seconds` alertadas no Grafana; `omega-watchdog.timer` no Alfa checa `/readyz` a cada 15 min e notifica ntfy/desktop |
| Snapshots ZFS | `hosts/alfa/hardware/storage.nix` | **Desligados** (`services.sanoid` removido); `zfs snapshot` manual quando necessário |
| Podman auto-update | `hosts/omega/services/podman.nix` | 04:00; falha → `backup-failure-notify@%n` |

## Onde cada coisa mora (mapa rápido)

| Precisa mudar… | Vá para |
| :--- | :--- |
| Host/features/monitor/deploy | `hosts/<host>/default.nix` + `modules/flake/hosts.nix` |
| Nova feature | `modules/<domínio>/<feature>.nix` registrando `flake.modules.nixos.<nome>` / `flake.modules.homeManager.<nome>` |
| Perfil de máquina | a lista `modules` em `hosts/<host>/default.nix` |
| Rede, IPs, chaves, domínio | `modules/flake/inventory.nix` |
| SO base de todos os hosts | `modules/system/base.nix`, `modules/system/` |
| Caches binários / proxy `ncro` | `modules/system/caches.nix` |
| Perfil compartilhado (desktop/dev/gaming/docker) | `modules/{desktop,dev,gaming,system}` |
| Alertas críticos (`backup-failure-notify@`) | `modules/services/alerts.nix` |
| Usuário (gui) | `modules/system/home-base.nix` + metades `flake.modules.homeManager.<feature>` de cada módulo |
| Driver GPU / áudio reutilizáveis | `modules/hardware/` |
| Boot/ZFS/periféricos do Alfa | `hosts/alfa/hardware/` |
| IA local (llama.cpp, Open-WebUI) | `modules/dev/ai/{llama-cpp,open-webui}.nix` |
| Serviços exclusivos do Alfa | `hosts/alfa/services/` |
| Serviços e catálogo HTTP da VPS | `hosts/omega/services/` + `hosts/omega/services/_catalog.nix` |
| Firewall/DNS do omega | `hosts/omega/firewall.nix`, `hosts/omega/services/technitium.nix` |
| Pacote/script local | `pkgs/<nome>.nix` (descoberta automática) |
