# 00 · Índice da Infraestrutura NixConfig

> **Fonte canônica de regras:** [`AGENTS.md`](../AGENTS.md) (arquitetura, segurança, checklist de validação).
> **Fonte canônica de operação:** [`README.md`](../README.md) (comandos, catálogo de serviços).
> Este cofre (`ai/brain/`) é a **memória técnica durável** para agentes: sobrevive à compactação de contexto,
> evita reler ~100 arquivos `.nix` e registra decisões/workarounds que o código sozinho não explica.
> Ele **não substitui** as regras do `AGENTS.md` nem a wiki de sessão do `ai-memory`.

## Notas

| Nota | Conteúdo |
| :--- | :--- |
| [[01-ARQUITETURA-E-HOSTS]] | Topologia, hosts, hardware, rede/VPN, composição de módulos, serviços e portas |
| [[02-MODULOS-E-DECISOES]] | ADRs, padrões de módulo/opção, segregação NixOS × Home Manager, segredos, firewall |
| [[03-BUGS-E-WORKAROUNDS]] | Regressões conhecidas, workarounds de kernel/GPU/ZFS/rede e armadilhas de inputs |
| [[04-ROADMAP-E-AUDITORIA]] | Pendências, hardening e próximos passos |
| [[05-RUNBOOK-RECUPERACAO]] | Recuperação de hosts, chaves e restore de backups |

## Grafo estrutural (Graphify)

```bash
nix run .#graphify-nix                 # reindexa módulos + workflows e clusteriza
graphify query "quais módulos habilitam traefik"
graphify query "quem usa o input chaotic" --budget 800
graphify path --undirected "host:Alfa" "service:immich"
graphify explain "option:inventory.netbirdIps"
```

* Artefatos (`graph.json`, `graph.html`, `GRAPH_REPORT.md`, caches) ficam em `graphify-out/` — **gitignored**.
* Extrator: `ai/graphify-nix.py` (regex ancorada em tokens Nix; o Graphify 0.9.x não tem gramática Nix).
* Config: [`.graphifyrc`](../.graphifyrc). O `graphify` também está no `devShells.default` e no perfil Home Manager `dev`.
* Prefixos de id: `nix:`, `doc:`, `host:`, `role:`, `option:`, `input:`, `service:`, `container:`, `unit:`, `secret:`, `secretfile:`.

## Hosts

| Host | Plataforma | Usuário | IP NetBird (`wt0`) | Boot / FS | Roles |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Alfa` | `x86_64-linux` | `gui` (Home Manager) | `100.104.157.198` | `systemd-boot` + `sbctl` + OpenZFS (`zpool`) | `desktop`, `dev`, `gaming`, `docker`, `performance` |
| `omega` | `aarch64-linux` | `nixos` (sem HM) | `100.104.151.223` | `systemd-boot` + Disko (`/dev/sda`, OpenZFS `zroot`) | `server` (srvos), `cloud-backup` (headless) |

Domínio: `darkgui.com.br` · Malha: NetBird `100.64.0.0/10` · State version: `25.11` nos dois hosts.

## Outputs do flake

Wrapper estável (`import ./.tack`). Os inputs vivem em `.tack/pins.toml` + `pins.lock.json` (nunca edite `flake.nix`).

| Output | Origem |
| :--- | :--- |
| `nixosConfigurations.{Alfa,omega}` | `modules/flake/hosts.nix` |
| `deploy.nodes.omega` (`magicRollback`, `autoRollback`; Alfa usa `nh`) | idem |
| `checks.<system>` (`deployChecks` por arquitetura) | idem |
| `hydraJobs.nixos-*` e `home-*` | idem (avaliação paralela via `nix-eval-jobs`) |
| `packages.<system>.{topmem,kerver,game-performance,zink-run,graphify-nix}` | `pkgs/` via `modules/flake/packages.nix` (também `overlays.default`) |
| `devShells.default` | `modules/flake/tooling.nix` (`perSystem`) |
| `formatter` | `treefmt-nix` (`nixfmt` + `deadnix`) |
| `topology.<system>` | `nix-topology` (`modules/flake/topology.nix`) |

## Inputs principais (`.tack/pins.toml`)

- **Base:** `nixpkgs` (segue `chaotic/nixpkgs`), `chaotic` (kernel/ZFS/Mesa/Proton CachyOS), `home-manager/master`.
- **Núcleo do flake:** `flake-parts`, `tack` (CLI pinada), `import-tree`, `treefmt-nix`, `git-hooks`.
- **Infra:** `disko`, `disko-zfs` (Alfa), `quadlet-nix`, `deploy-rs`, `sops-nix`, `srvos` (feature `server`), `nix-topology`, `nix-index-database`, `nix-flatpak`.
- **Desktop/Wayland:** `niri` (niri-nix), `umbriel`, `mangowm`, `stylix`, `noctalia`, `noctalia-greeter`, `luciole`.
- **Apps/Gaming:** `aagl`, `latencydevil`, `optiscaler-client`, `nixcord`, `zen-browser`, `antigravity-nix`, `nox-extension-developer`.
- Regra de `follows` e pinagem: ver [[02-MODULOS-E-DECISOES]] (ADR-001/ADR-002).

## Árvore de diretórios (resumida)

```text
/etc/nixos
├── flake.nix · .tack/          # wrapper + pins (pins.toml/pins.lock.json/resolver)
├── AGENTS.md · AGENT.md        # regras para agentes (+ protocolo de contexto)
├── README.md                   # operação e catálogo de serviços
├── .graphifyrc                 # config do Graphify
├── ai/brain/                      # esta memória (Markdown + wikilinks)
├── .forgejo/{workflows,scripts}# CI: check.yml, update.yml, pins-lock-diff.sh
├── secrets/{alfa,omega}.yaml   # sops + age (NUNCA ler/descriptografar)
├── modules/
│   ├── flake/                  # registry.nix, hosts.nix, inventory.nix, topology.nix, tooling.nix
│   ├── system/                 # base, nix, caches, security, network, git-sync, shell, linuxtoys, docker, home-base, dev-tools
│   ├── hardware/               # intel-arc, audio-lowlatency
│   ├── services/               # alerts, monitoring, llama-cpp, open-webui
│   ├── desktop/                # apps/tema/shell (+ noctalia/, social/, sessions/ com os compositores/DEs)
│   ├── dev/                    # toolchain e agentes de IA do usuário
│   └── gaming/                 # Steam, gamemode, gamescope e MangoHud
├── hosts/{alfa,omega}/         # hardware/, services/ (`_catalog.nix`), sops.nix, firewall.nix…
├── pkgs/                       # topmem, kerver, game-performance, zink-run, graphify-nix
└── pkgs/                       # derivações; overlay em modules/flake/packages.nix
```

## Checklist rápido antes de mexer

1. Leia esta nota + [[01-ARQUITETURA-E-HOSTS]] e consulte o grafo para o alvo.
2. `git add -N`/`git add` de qualquer arquivo novo **antes** de `nix flake check` (flake avalia só o que está no Git).
3. Alterou input? `nix run .#tack -- update`. Alterou serviço/arquitetura? atualize a nota correspondente.
4. Validação: `nix fmt` → `nix develop -c statix check -i '.tack/**' .` → `deadnix --fail --exclude '.tack/**' .` → `nix flake check --no-build --all-systems` → dry-build dos dois hosts.
