<div align="center">

# ❄️ NixConfig

**Infraestrutura Declarativa NixOS — Workstation `Alfa` + VPS `omega`**

Desde 22/07/2025

> `nixpkgs` acompanha `nixpkgs-unstable` (via `chaotic/nyx`) com `system.stateVersion = "25.11"`.

[![NixOS](https://img.shields.io/badge/NixOS-unstable-blue?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![Flakes](https://img.shields.io/badge/Flakes-enabled-7c3aed?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)]()

</div>

---

## 🖥️ Visão Geral dos Hosts

Os hosts se comunicam de forma privada pela malha WireGuard/NetBird (`wt0`, faixa `100.64.0.0/10`) definida em `modules/common/inventory.nix`:

| Host | Arquitetura | Função | Usuário | IP NetBird (`wt0`) | Roles Ativos |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming / IA | `gui` | `100.104.157.198` | `desktop`, `dev`, `gaming`, `docker` |
| **omega** | `aarch64-linux` | VPS Headless (Serviços nativos + Podman) | `nixos` | `100.104.151.223` | `—` |

> 💡 O **Alfa** possui `boot.binfmt.emulatedSystems = [ "aarch64-linux" ]` em `modules/alfa/default.nix`, permitindo avaliar e construir derivações do **omega** localmente quando necessário.

---

## 🔗 Links dos Serviços Hospedados

### 🌐 Acesso Público (HTTPS via Traefik no `omega`)

Todos os subdomínios abaixo usam o domínio `darkgui.com.br` com TLS automático (Let's Encrypt) e proteção de rate-limit/Fail2ban via [Traefik](modules/omega/services/traefik.nix):

| Serviço | Link | Finalidade | Onde roda (Backend) |
| :--- | :--- | :--- | :--- |
| **Glance** | https://home.darkgui.com.br | Dashboard central e portal de serviços | `omega` (`127.0.0.1:8091`) |
| **Gatus** | https://status.darkgui.com.br | Status page e healthchecks com alertas | `omega` (`127.0.0.1:3001`) |
| **Beszel** | https://metrics.darkgui.com.br | Monitoramento de CPU, GPU, disco e containers | `omega` (`127.0.0.1:8090`) |
| **ntfy** | https://ntfy.darkgui.com.br | Servidor de notificações push (`infra-alerts`) | `omega` (`127.0.0.1:2586`) |
| **Vaultwarden** | https://vault.darkgui.com.br | Cofre de senhas (compatível com Bitwarden) | `omega` (`127.0.0.1:8080`) |
| **Forgejo** | https://git.darkgui.com.br | Servidor Git self-hosted + Runner CI | `omega` (`127.0.0.1:3000`) |
| **SearXNG** | https://searxng.darkgui.com.br | Metabuscador privado | `omega` (`127.0.0.1:8888`) |
| **Miniflux** | https://rss.darkgui.com.br | Leitor de feeds RSS | `omega` (`127.0.0.1:8092`) |
| **Karakeep** | https://links.darkgui.com.br | Bookmarks / Read-later com auto-tag por IA | `omega` (`127.0.0.1:3002`) |
| **NetBird** | https://netbird.darkgui.com.br | Painel e coordenação da malha VPN | `omega` (Podman `172.30.0.2/3`) |
| **Technitium DNS** | https://dns.darkgui.com.br | Painel web do servidor DNS recursivo/bloqueio | `omega` (Podman `172.30.0.53:5380`) |
| **Immich** | https://photos.darkgui.com.br | Galeria de fotos/vídeos com ML na Arc B570 | **Alfa** (`100.104.157.198:2283` via `wt0`) |

---

### 🔒 Acesso Privado (Malha NetBird `wt0`)

Serviços restritos à interface `wt0` no firewall — acessíveis apenas quando conectado à VPN NetBird:

#### No `omega` (`100.104.151.223`)
| Serviço | Endereço | Finalidade | Módulo |
| :--- | :--- | :--- | :--- |
| **Syncthing** | `http://100.104.151.223:8384` | Interface web de sincronização P2P | `modules/omega/services/syncthing.nix` |
| **Atuin Server** | `http://100.104.151.223:8889` | Sincronização criptografada de histórico do shell | `modules/omega/services/atuin.nix` |
| **Harmonia** | `http://100.104.151.223:5000` | Cache binário Nix (`aarch64-linux`) | `modules/omega/services/harmonia.nix` |

#### No `Alfa` (`100.104.157.198`)
| Serviço | Endereço | Finalidade | Módulo |
| :--- | :--- | :--- | :--- |
| **Immich (direto)** | `http://100.104.157.198:2283` | Acesso direto pela VPN sem passar pelo Traefik | `modules/alfa/services/immich.nix` |
| **llama.cpp (proxy)** | `http://100.104.157.198:11434` | API LLM exposta na `wt0` (usada pelo Karakeep) | `modules/alfa/services/ai.nix` |
| **Harmonia** | `http://100.104.157.198:5000` | Cache binário Nix (`x86_64-linux`) | `modules/alfa/services/harmonia.nix` |
| **Beszel Agent** | `100.104.157.198:45876` | Coleta de métricas (GPU `intel_sysfs`, S.M.A.R.T., ZFS) | `modules/alfa/services/monitoring.nix` |

---

### 💻 Acesso Local (`localhost` no `Alfa`)

Serviços vinculados exclusivamente a `127.0.0.1` na workstation:

| Serviço | Endereço | Finalidade | Módulo |
| :--- | :--- | :--- | :--- |
| **Open-WebUI** | `http://127.0.0.1:3080` | Interface web de chat para os modelos locais (+ SearXNG) | `modules/alfa/services/ai.nix` |
| **llama.cpp** | `http://127.0.0.1:8080` | Servidor Vulkan multi-modelo sob demanda (HuggingFace) | `modules/alfa/services/ai.nix` |
| **Syncthing / Sunshine** | Portas padrão locais | Sincronização do usuário e streaming de jogos (VA-API) | `modules/roles/desktop/network.nix`, `modules/alfa/services/streaming.nix` |

---

## 🧩 Arquitetura Dendritic (`flake-parts` + `import-tree`)

Este repositório segue o padrão **dendritic**: todo arquivo `.nix` dentro de `modules/` (exceto prefixados com `_`) é importado automaticamente como módulo `flake-parts` via `import-tree`. A orquestração central fica em `modules/flake/hosts.nix`:

```text
common.{nixos,home}  ──┐
roles.<nome>.{nixos,home} ──┼──▶ hosts.<nome> ──▶ nixosConfigurations + deploy-rs
hosts.<nome>.{nixos,home} ──┘
```

- **`modules/common/`**: aplicado automaticamente a **todos** os hosts (`inventory.nix`, `base.nix`, `caches.nix`, `nix.nix`, `security.nix`, `services.nix`, `shell.nix`). Por incluir o `omega` (headless `homeUser = null`), não recebe dependências gráficas.
- **`modules/roles/`**: perfis reutilizáveis ativados por host via `roles = [ ... ]`:
  - `desktop`: interfaces Wayland/DEs, Stylix, Noctalia, rede, apps gráficos e CLI.
  - `dev`: `direnv` + `nix-direnv`, `programs.mcp`, Zed (integrado ao `llama.cpp`), Antigravity, OpenCode, LM Studio, Godot e LSPs.
  - `gaming`: Steam, Gamescope, Gamemode, LatencyDevil, AAGL, MangoHud + MangoJuice.
  - `docker`: daemon Docker com `autoPrune` e rotação de logs.
- **`modules/alfa/`** e **`modules/omega/`**: hardware, boot, storage, firewall e serviços exclusivos de cada máquina.
- **`flake.nix`**: **gerado automaticamente** pelo `flake-file` a partir de `modules/flake/inputs.nix` (nunca edite `flake.nix` manualmente).

> **Como adicionar uma nova máquina (ex.: notebook `beta`):**
> Crie `modules/beta/default.nix` definindo `hosts.beta = { system = "x86_64-linux"; homeUser = "gui"; roles = [ "desktop" "dev" ]; monitor = { ... }; ... };`. Ela herdará automaticamente toda a base `common` e os `roles` escolhidos.

---

## 🛠️ Destaques Técnicos por Host

### 🖥️ Alfa (Workstation)
- **Seletor único de interface:** altere `desktop` em `modules/roles/desktop/interfaces/default.nix` (opções: `umbriel`, `hyprland`, `niri`, `mango`, `kde`, `gnome`, `cosmic`; **ativo: `umbriel`**). Apenas a interface selecionada entra no closure. Os compositores Wayland usam **Noctalia Shell** (`noctalia.service`) e **Noctalia Greeter** com sincronização dinâmica de tema/wallpaper.
- **Kernel & Storage:** `linuxPackages_cachyos` + `zfs_cachyos` (`autoScrub`, `trim`, Sanoid em `zpool/home`, `httm`, ZED alertando no `ntfy`, ZFS ARC limitado entre `1 GiB` e `12 GiB`) + Lanzaboote (Secure Boot + UKI) + `/boot` restrito (`0077`) + ZRAM `zstd` 40%.
- **CPU, Áudio & Gaming:** `amd_pstate=active`, `scx_lavd --autopilot` (sem `ananicy-cpp`), `ntsync`, BBR TCP, PipeWire low-latency (`quantum = 512`) e Steam com Proton-GE / Proton-CachyOS.
- **GPU Intel Arc B570 (`xe`):** `chaotic.mesa-git` (64/32-bit), **LACT**, VA-API `iHD` zero-copy no MPV, Intel Compute Runtime, OpenCL/Vulkan acelerando **Immich** e **llama.cpp**.

### ☁️ omega (VPS ARM64)
- **Sistema & Storage:** particionamento declarativo via **Disko** (`/boot` vfat `0077` + `/` ext4 `noatime`), `nix.optimise` automático às `03:45`, ZRAM `zstd` 50% e tuning BBR TCP.
- **Containers & Proxy:** Podman (`dockerCompat` + `podman-auto-update.timer`), Traefik nativo com `accessLog` alimentando a jail `traefik-auth` do Fail2ban, gRPC h2c e passthrough TLS para o NetBird.
- **Backups & Alertas:** backups automatizados para Proton Drive e Dropbox (`Forgejo`, `Vaultwarden`, dump PostgreSQL do `Atuin`, `NetBird`, `Technitium DNS`) + **Restic** criptografado (`restic-backups-proton` às `05:00`), com alertas críticos via `backup-failure-notify@.service` para o **ntfy**.
- **Firewall (`nftables`):** apenas `22`, `80`, `443`, `222` (Git SSH) e `3478/udp` (STUN) abertos publicamente; serviços administrativos, DNS, Harmonia, Atuin e Syncthing ficam restritos à `wt0`.

---

## 📦 Estrutura do Repositório

```text
/etc/nixos/
├── .sops.yaml                      # Regras de criptografia e chaves age do SOPS
├── flake.lock
├── flake.nix                       # GERADO — regenere com `nix run .#write-flake`
├── secrets/                        # Segredos criptografados (sops-nix)
│   ├── alfa.yaml                   # Segredos do Alfa
│   └── omega.yaml                  # Segredos do omega
└── modules/                        # Módulos flake-parts auto-importados (import-tree)
    ├── flake/                      # Infraestrutura do flake (inputs, hosts, topology)
    ├── common/                     # Base compartilhada entre todos os hosts
    ├── roles/                      # Perfis reutilizáveis (desktop, dev, gaming, docker)
    ├── alfa/                       # Hardware e serviços exclusivos do Alfa
    └── omega/                      # Disco, firewall e serviços da VPS omega
```

---

## 🚀 Guia Rápido de Operação

### Validação & Formatação
```bash
nix fmt                                      # Formata (nixfmt + deadnix)
nix develop -c statix check .                # Lint (esperado: 0 avisos)
nix flake check --no-build --all-systems     # Valida avaliação e deployChecks
```

### Aplicar Mudanças & Deploy
```bash
# Local (Alfa)
nh os switch                                 # Rebuild local (atalho fish: upd)
deploy /etc/nixos#Alfa                       # Via deploy-rs (atalho: deploy-alfa)

# Remoto (VPS omega — com magicRollback)
deploy /etc/nixos#omega                      # Atalhos fish: updo / deploy-omega

# Ambos os hosts
deploy /etc/nixos                            # Atalho fish: deploy-all
upda                                         # Switch no Alfa + deploy no omega
```

### Manutenção do Flake & Diagnóstico
```bash
nix run .#write-flake                        # Regenera flake.nix após editar inputs.nix (atalho: flakeadd)
nix flake update <input>                     # Atualiza apenas um input específico
nh clean --keep-since 8d --keep 7            # Limpa gerações antigas
kerver                                       # Diagnóstico rápido de kernel/CPU/scheduler (Alfa)
topmem                                       # Processos por uso de memória (Alfa)
noctalia config validate ~/.config/noctalia/config.toml
umbriel config validate -c ~/.config/umbriel/config.toml
```

---

## 🔐 Segredos (`sops-nix` + `age`)

Os segredos ficam criptografados em `secrets/alfa.yaml` e `secrets/omega.yaml` seguindo as regras de `.sops.yaml` (o `omega` não possui permissão para descriptografar `secrets/alfa.yaml`). Nunca armazene ou exponha segredos em texto plano nos arquivos `.nix`.

---

## 📋 Principais Inputs do Flake

| Input | Consumido em | Uso |
| :--- | :--- | :--- |
| `nixpkgs` (unstable) | `modules/flake/hosts.nix` | Canal principal (segue `chaotic`) |
| `chaotic` (nyx) | `modules/alfa/default.nix` | Kernel CachyOS, ZFS CachyOS, Mesa-git, Proton-CachyOS |
| `home-manager` | `modules/flake/hosts.nix` | Gestão declarativa do usuário (`gui`) |
| `disko` | `modules/omega/default.nix` | Particionamento declarativo do `omega` |
| `deploy-rs` | `modules/flake/hosts.nix` | Deploy remoto multi-host com `magicRollback` |
| `sops-nix` | `modules/flake/hosts.nix` | Segredos criptografados com `age` |
| `lanzaboote` | `modules/alfa/hardware/boot.nix` | Secure Boot com `systemd-boot` + UKI |
| `flake-parts` / `flake-file` / `import-tree` | `modules/flake/` | Arquitetura dendritic e geração do `flake.nix` |
| `treefmt-nix` / `git-hooks` | `modules/flake/inputs.nix` | Formatação (`nixfmt` + `deadnix`) e pre-commit (`statix`) |
| `nix-topology` | `modules/flake/topology.nix` | Diagramas automáticos de rede/infraestrutura |
| `stylix` | `modules/roles/desktop/theme/default.nix` | Temas Base16, fontes, ícones e cursores |
| `noctalia` / `noctalia-greeter` | `modules/roles/desktop/interfaces/` | Shell Wayland e Display Manager (`greetd`) |
| `umbriel` / `niri` / `mangowm` | `modules/roles/desktop/interfaces/` | Compositores Wayland |
| `aagl` / `latencydevil` / `optiscaler-client` | `modules/roles/gaming/default.nix` | Gaming e baixa latência |
| `nixcord` / `zen-browser` | `modules/roles/desktop/apps/` | Equibop/Discord e Zen Browser |
| `antigravity-nix` | `modules/roles/dev/default.nix` | Google Antigravity App, IDE e CLI (`agy`) |

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
