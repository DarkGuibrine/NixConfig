# AGENTS.md — Guia de Arquitetura e Operação (`/etc/nixos`)

Infra multi-host declarativa: **Alfa** (workstation `x86_64-linux`) e **omega**
(VPS `aarch64-linux`), com **Lix**, **flake-parts**, **import-tree**, **tack**,
**sops-nix** e **deploy-rs**.

Qualquer agente ou automação deve ler este arquivo antes de propor ou editar algo.

---

## 1. Regras invioláveis

1. **Nunca edite `flake.nix` à mão.** Inputs vivem em `.tack/pins.toml` (declaração)
   e `.tack/pins.lock.json` (lock); `.tack/default.nix` é gerado pelo `tack`.
   ```bash
   nix run .#tack -- add <nome> <url>   # adiciona pin
   nix run .#tack -- rm <nome>          # remove pin
   nix run .#tack -- look               # mostra drift sem tocar no lock
   nix run .#tack -- update [nome…]     # atualiza (alias Fish: pinupd)
   ```
2. **Preserve a estratégia de cache dos inputs.**
   `nixpkgs` segue `chaotic/nixpkgs` (cache de `linuxPackages_cachyos`,
   `zfs_cachyos`, `chaotic.mesa-git`, `Proton-CachyOS`). `niri`, `umbriel`,
   `noctalia`, `noctalia-greeter`, `luciole`, `punktfunk` e `quadlet-nix` **não** declaram
   `follows` (perderiam cache/compatibilidade binária). Nada de `[all_follow]`.
3. **Um arquivo = uma feature.** NixOS e Home Manager da mesma feature vivem no
   **mesmo arquivo** (`flake.modules.nixos.desktop-theme` e
   `flake.modules.homeManager.desktop-theme` lado a lado);
   só divida em pasta com `default.nix` (ex.: `desktop/sessions/umbriel/`) quando o arquivo
   passar de ~250 linhas.
   Não use `imports = [ ... ]` para juntar arquivos:
   o `import-tree` auto-importa tudo em `modules/` e `hosts/`. Arquivo cujo nome
   começa com `_` é **ignorado** — use apenas para artefatos que não são módulos
   (ex.: `hosts/omega/services/_catalog.nix`, que é só dados). Lógica
   reutilizável vira feature com opção tipada (ex.: `cloud-backup`).
4. **Registre a feature, não o caminho.** Cada arquivo contribui com
   `flake.modules.nixos.<nome>` e/ou `flake.modules.homeManager.<nome>`
   (opção oficial do flake-parts, `flakeModules.modules`). Arquivos diferentes
   podem declarar o **mesmo** nome: as definições se mesclam.
   **Sem `specialArgs`:** `inputs` e `inventory` entram por closure (argumentos do
   módulo flake-parts do arquivo, ex.: `{ config, inputs, ... }: let inherit (config)
   inventory; in`). Dados do host vêm da opção tipada `config.host.{name,user,desktop,monitor}`
   (no Home Manager: `osConfig.host.*`).
5. **O host é o manifesto.** `hosts/<host>/default.nix` lista em `modules` e
   `homeModules` **todas** as features daquela máquina, na ordem de leitura, com
   comentários por grupo. Não existe camada intermediária (bundles/perfis): ler
   esse arquivo responde "o que roda aqui". O conteúdo específico do host vai em
   `flake.modules.nixos.<hostname>` (`…nixos.alfa`, `…nixos.omega`).
6. **Consulte o MCP `nixos`** antes de usar opção ou pacote NixOS/Home Manager.
   Não invente atributos.
7. **Segredos:** `secrets/{alfa,omega}.yaml` (sops + age). Nunca leia,
   descriptografe ou cole valores; referencie apenas nomes de chaves/paths.
   Segredo só entra em processo via `sops.templates` → `environmentFile`.
   Nunca interpole segredo em `environment = { ... }` (vai para `/nix/store`).
8. **Toda mudança termina em commit atômico** após o checklist da Seção 5.

---

## 2. Fluxo de composição

```text
flake.nix  →  import ./.tack (pins)  →  flake-parts.mkFlake
              ├── import-tree ./modules   (features + wiring)
              └── import-tree ./hosts     (identidade e conteúdo de cada máquina)
```

`modules/flake/hosts.nix` materializa cada `hosts.<nome>`:

1. Opções do host: `system`, `homeUser`, `desktop`, `monitor{name,width,height,refresh,mode}`,
   `modules`, `homeModules`, `feature`, `deploy{...}`.
2. `nixosSystem` **não** recebe `specialArgs`. Módulos: overlays → identidade
   `host.*` (opção tipada, `readOnly`) → `sops-nix` →
   `flake.modules.nixos.<feature>` (na ordem de `modules`) → `flake.modules.nixos.<host>`.
3. Com `homeUser != null`: `home-manager.nixosModules.home-manager`
   (`useGlobalPkgs`, `useUserPackages`) com `flake.modules.homeManager.<feature>`.
4. `deploy.nodes.<host>` sai de `hosts.<h>.deploy` (Alfa tem `deploy.enable = false`:
   aplica-se com `nh`); `hydraJobs` expõe
   `nixos-<host>` e `home-<host>-<user>` para `nix-eval-jobs` no CI.

### Layout

```text
ai/                      AGENTS.md (guia completo), AGENT.md e ai/brain/ (notas)
modules/
├── flake/               wiring: hosts, inventory, packages, tooling
├── system/              camada de SO: base (NixOS+HM), nix, caches, security, network,
│                        performance, git-sync, shell, docker
├── hardware/            drivers e tuning reutilizáveis (intel-arc, audio-lowlatency)
├── services/            serviços reutilizáveis (alerts, cloud-backup, monitoring, observability)
├── desktop/             core/ (desktop base), greeter, theme, luciole, noctalia/,
│                        sessions/ (umbriel, niri, kde)
├── dev/                 toolchain, dev-tools, `direnv`, e stack de IA unificada em `dev/ai/`
└── gaming/              Steam, gamemode, gamescope, MangoHud e Punktfunk
hosts/<host>/            identidade, hardware e serviços exclusivos (omega usa `_catalog.nix`)
pkgs/                    derivações puras (callPackage), sem registro manual
```

### Escolher o compositor

Não existe enum de desktop. Trocar de WM = trocar uma linha nas duas listas do
host:

```nix
# hosts/<host>/default.nix
modules     = [ … "desktop-umbriel" ];   # ou desktop-niri, desktop-hyprland…
homeModules = [ … "desktop-umbriel" ];
```

Desktops com display manager próprio usam `desktop-autologin` no lugar de
`desktop-greeter`.

`hosts.<h>.desktop` é apenas informativo (vira `config.host.desktop` para módulos
que precisam saber qual compositor está ativo).

---

## 3. Matriz de risco

| Domínio | Regra |
| :--- | :--- |
| **SSH & firewall (omega)** | Mantenha `22/tcp` **público** (acesso de emergência se o NetBird cair). CrowdSec LAPI em `127.0.0.1:8085` (não `:8080`, é do Vaultwarden); whitelist de `127.0.0.0/8`, `172.30.0.0/24`, `100.64.0.0/10`. |
| **DNS & quadlets (omega)** | Imagens de registry em `:latest` com `autoUpdate = "registry"` (`darkgui-site` agora é serviço systemd nativo endurecido em `127.0.0.1:8095`). Nunca `pull = "newer"`/`"always"` em `dns-server`/`netbird-*` (use `missing`); preserve `After/Requires = dns-server.service`, `omega-dns-isolation` (`forward-filter` protegendo `172.30.0.0/24` e liberando `172.30.0.2:3478/udp`) e `services.resolved.dnsDelegates`. |
| **NetBird hardened** | `services.netbird.clients.default` usa `hardened = true` e `interface = "wt0"`. No `omega`, `dir.state` e `StateDirectory` ficam isolados em `/var/lib/netbird-client` (migrados por `netbird-client-migrate.service`) para não colidir com `/var/lib/netbird` dos quadlets server/proxy. |
| **Forgejo runner (omega)** | Executa apenas jobs `nixos:host` sem acesso ao socket rootful do Podman (evita escape para root). |
| **Binds na `wt0`** | Serviço que escuta em `100.104.x.x` exige `net.ipv4.ip_nonlocal_bind = 1` (ou `FreeBind = true` nos proxies `systemd-socket-proxyd` de `ntfy`/`victorialogs`/`llama-cpp`) e porta liberada em `firewall.interfaces.wt0`. |
| **Boot, disco & ZFS** | Cuidado em `hardware-configuration.nix`, `disk-config.nix`, assinatura `sbctl` do systemd-boot (`/var/lib/sbctl`, backup semanal cifrado em `/var/backups/sbctl-keys.tar.gz.age`) e datasets. ZFS e o import do `chaotic` ficam no host. Docker usa `overlay2` com `bindsTo = [ zfs-mount.service ]`. |
| **Scheduler (Alfa)** | `scx_lavd` via `scx-loader` (`Auto`) + `amd_pstate=active`. **Não** adicione `ananicy-cpp`, `system76-scheduler`, `renice` ou governor manual. |
| **Wayland / greeter** | O greeter não fixa `wallpaper`/`theme_mode` (quebra o `greeter_sync`). O comando de sessão é declarado pelo compositor (`initial_session.command`). Noctalia sobe por `wayland.systemd.target` = target do compositor (`umbriel-session.target` / `niri-session.target`) e seus plugins `official`/`community` vêm do flake, não de git solto (ADR-030). |
| **Tokens no shell** | Nunca exporte tokens na sessão (`set -gx`): agentes herdam o ambiente. Use `shell.ghTokenFile` + `with-gh-token`. |
| **Shell** | Preserve a guarda Bash→Fish em `modules/system/shell.nix` (`$-` interativo, sem `BASH_EXECUTION_STRING`, sem `IN_NIX_SHELL`); sem ela `deploy-rs`, `scp`, `rsync` e `nix develop` quebram. |
| **IA / `ai-memory`** | `modules/dev/ai/` centraliza agentes (`antigravity`, `opencode`), `zed`, `llama-cpp`, `open-webui` (Docker sem `--network=host`, `127.0.0.1:3080:8080`), serviço `ai-memory`, backup da wiki e `programs.mcp`. Skills são gerenciadas por `agent-skills-nix` (`skills.nix`): fontes upstream pinadas pelo `tack` + autorais em `modules/dev/ai/skills/`; regras e `tool-guard.py` ficam em `assets/shared/`; `_models.nix` é o SSOT de modelos; `_mcp.nix` gera os servidores MCP de todos os clientes; settings do OpenCode em `assets/opencode/settings.json`; só auth/estado runtime e `config.json`/`plugins/` do Antigravity seguem mutáveis. |

---

## 4. Pacotes e segredos

- Derivação local: `pkgs/<nome>.nix` recebendo só dependências explícitas;
  `modules/flake/packages.nix` descobre o arquivo sozinho e expõe
  `pkgs.<nome>` (overlay) e `.#packages.<system>.<nome>`.
- Segredo novo: declare em `sops.secrets."<escopo>/<chave>"`; para `.env`,
  use `sops.templates."<nome>.env"` + `environmentFile`.
- Ao rotacionar destinatários: `sops updatekeys secrets/<arquivo>.yaml`.

---

## 5. Checklist de validação

Leve durante a edição; completo antes do commit.

```bash
nix fmt
nix develop -c statix check -i '.tack/**' .
nix develop -c deadnix --fail --exclude '.tack/**' .
nix flake check --no-build --all-systems
nix build .#nixosConfigurations.Alfa.config.system.build.toplevel  --dry-run --no-link
nix build .#nixosConfigurations.omega.config.system.build.toplevel --dry-run --no-link
```

Atalhos: `just check` (= `nix run .#check`), `just fmt`, `just drift`,
`just verify-config` (valida Noctalia/Umbriel/Luciole com os binários pinados e
falha em `WARN` inesperado — o `checkConfig` do Home Manager só falha em erro).
Aplicar: `nh os switch` (Alfa), `deploy /etc/nixos#omega` (VPS) — **nunca os
dois no mesmo switch**. `just boot` ativa no próximo boot; `just dry` (`nh os build
--dry`) mostra o que seria construído/baixado.

Novo arquivo `.nix` precisa de `git add` **antes** de qualquer avaliação
(o avaliador de flakes ignora arquivos não rastreados).

---

## 6. Convenções

- Comentários no código só quando **extremamente necessário**: o código deve se
  explicar sozinho; nada de comentário narrando o que a linha já diz nem cabeçalho
  decorativo. Quando houver, em **PT-BR** e focado no *porquê*.
- `description` de opções: só quando agrega contexto que o nome não dá; em **PT-BR**.
- `lib.mkForce` só com justificativa no comentário; prefira `mkDefault`.
- Commits: `<tipo>(<escopo>): <imperativo>`; sem `--no-verify`, `--amend`
  publicado ou `rebase` sem pedido.
- Ao mudar hosts, portas, serviços ou fluxo operacional, atualize `README.md`
  e a nota correspondente em `ai/brain/`.

---

## 7. Protocolo de contexto

1. **Antes de editar módulos ou gerar planos:** leia `ai/brain/00-INDEX.md` e
   `ai/brain/01-ARQUITETURA-E-HOSTS.md` (e notas vinculadas). Vale especialmente
   após compactação de contexto.
2. **Impacto:** antes de mexer em opções compartilhadas ou inputs, use `rg -n`
   para localizar todos os consumidores no repositório.
3. **Depois de alterar** arquitetura, rede, serviço, workaround ou falha de build:
   atualize a nota certa —
   topologia/hardware/serviços → `[[01-ARQUITETURA-E-HOSTS]]`;
   decisão/padrão → `[[02-MODULOS-E-DECISOES]]` (ADR numerado);
   bug/workaround → `[[03-BUGS-E-WORKAROUNDS]]`;
   pendência/hardening → `[[04-ROADMAP-E-AUDITORIA]]`.
4. **Limites:** `ai/brain/` nunca contém segredos nem valores descriptografados.
   O cofre do Obsidian do usuário é `~/Documentos/Obsidian Vault`; `ai/brain/` é
   a pasta de notas do repositório (não crie outro vault nem versione `.obsidian/`).
