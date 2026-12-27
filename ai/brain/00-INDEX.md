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

## Hosts

| Host | Plataforma | Usuário | IP NetBird (`wt0`) | Boot / FS | Perfil |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Alfa` | `x86_64-linux` | `gui` (Home Manager) | `100.104.157.198` | `systemd-boot` + `sbctl` (backup semanal cifrado) + OpenZFS (`zpool`) | Workstation (`umbriel` / `niri` / `kde`) |
| `omega` | `aarch64-linux` | `nixos` (sem HM, login `bash`) | `100.104.151.223` | `systemd-boot` + Disko (`/dev/sda`, OpenZFS `zroot`) | VPS headless |

Domínio: `darkgui.com.br` · Malha: NetBird `100.64.0.0/10` · State version: `25.11` nos dois hosts.

## Outputs do flake

Wrapper estável (`import ./.tack`). Os inputs vivem em `.tack/pins.toml` + `pins.lock.json` (nunca edite `flake.nix`).

| Output | Origem |
| :--- | :--- |
| `nixosConfigurations.{Alfa,omega}` | `modules/flake/hosts.nix` |
| `deploy.nodes.omega` (`magicRollback`, `autoRollback`; Alfa usa `nh`) | idem |
| `checks.<system>` (`deployChecks` por arquitetura) | idem |
| `hydraJobs.nixos-*` e `home-*` | idem (avaliação paralela via `nix-eval-jobs`) |
| `packages.<system>.{topmem,kerver,game-performance,zink-run}` | `pkgs/` via `modules/flake/packages.nix` (também `overlays.default`) |
| `devShells.default` | `modules/flake/tooling.nix` (`perSystem` com `overlays.default`) |
| `formatter` | `treefmt-nix` (`nixfmt` + `deadnix`) |

## Inputs principais (`.tack/pins.toml`)

- **Base:** `nixpkgs` (segue `chaotic/nixpkgs`), `chaotic` (kernel/ZFS/Mesa/Proton CachyOS), `home-manager/master`.
- **Núcleo do flake:** `flake-parts`, `tack` (CLI pinada), `import-tree`, `treefmt-nix`, `git-hooks`.
- **Infra:** `disko`, `quadlet-nix`, `deploy-rs`, `sops-nix`, `nix-index-database`, `darkgui-site`.
- **Desktop/Wayland:** `niri` (niri-nix), `umbriel`, `stylix`, `noctalia`, `noctalia-greeter`, `luciole`.
- **Apps/Gaming:** `aagl`, `latencydevil`, `optiscaler-client`, `punktfunk`, `nixcord`, `zen-browser`, `antigravity-nix`, `nox-extension-developer`, `mcp-nixos`, `agent-skills` (+ 7 repos `fetch`).
- Regra de `follows` e pinagem: ver [[02-MODULOS-E-DECISOES]] (ADR-001/ADR-002).

## Árvore de diretórios (resumida)

```text
/etc/nixos
├── flake.nix · .tack/          # wrapper + pins (pins.toml/pins.lock.json/resolver)
├── AGENTS.md · ai/             # regras para agentes (+ ai/brain/)
├── README.md                   # operação e catálogo de serviços
├── .forgejo/{workflows,scripts}# CI: check.yml, update.yml, pins-lock-diff.sh
├── secrets/{alfa,omega,backrest}.yaml # sops + age (NUNCA ler/descriptografar)
├── modules/
│   ├── flake/                  # hosts.nix, inventory.nix, packages.nix, tooling.nix
│   ├── system/                 # base (NixOS+HM), nix, caches, security, network, performance, git-sync, shell, docker
│   ├── hardware/               # intel-arc, audio-lowlatency
│   ├── services/               # alerts, cloud-backup, monitoring, observability
│   ├── desktop/                # core/, greeter, theme, luciole, noctalia/, sessions/ (umbriel, niri, kde)
│   ├── dev/                    # toolchain, dev-tools e agentes/IA em dev/ai/
│   └── gaming/                 # Steam, gamemode, gamescope, MangoHud e Punktfunk
├── hosts/{alfa,omega}/         # hardware/, services/ (`_catalog.nix`), sops.nix, firewall.nix…
└── pkgs/                       # topmem, kerver, game-performance, zink-run
```

## Checklist rápido antes de mexer

1. Leia esta nota + [[01-ARQUITETURA-E-HOSTS]] e use `rg -n` para checar consumidores.
2. `git add -N`/`git add` de qualquer arquivo novo **antes** de `nix flake check` (flake avalia só o que está no Git).
3. Alterou input? `nix run .#tack -- update`. Alterou serviço/arquitetura? atualize a nota correspondente.
4. Validação: `nix fmt` → `nix develop -c statix check -i '.tack/**' .` → `deadnix --fail --exclude '.tack/**' .` → `nix run .#drift` → `nix flake check --no-build --all-systems` → dry-build dos dois hosts.
