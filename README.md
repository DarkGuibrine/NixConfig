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

## 📑 Índice

- [🖥️ Visão Geral dos Hosts](#️-visão-geral-dos-hosts)
- [🗺️ Topologia & Fluxo de Rede](#️-topologia--fluxo-de-rede)
- [🔗 Links dos Serviços Hospedados](#-links-dos-serviços-hospedados)
- [🧩 Arquitetura Dendritic](#-arquitetura-dendritic)
- [🎨 Desktop & Interfaces (Alfa)](#-desktop--interfaces-alfa)
- [🛠️ Destaques Técnicos por Host](#️-destaques-técnicos-por-host)
- [🔐 Segurança, Firewall & Backups](#-segurança-firewall--backups)
- [📦 Estrutura do Repositório](#-estrutura-do-repositório)
- [🚀 Guia Rápido de Operação](#-guia-rápido-de-operação)
- [📋 Inputs do Flake](#-inputs-do-flake)

---

## 🖥️ Visão Geral dos Hosts

A infraestrutura é composta por dois nós interligados pela malha WireGuard/NetBird (`wt0`, faixa `100.64.0.0/10`) definida em [inventory.nix](modules/common/inventory.nix):

| Host | Arquitetura | Função | Usuário | IP NetBird (`wt0`) | Roles Ativos |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming / IA | `gui` | `100.104.157.198` | `desktop`, `dev`, `gaming`, `docker` |
| **omega** | `aarch64-linux` | VPS Headless (Serviços nativos + Podman) | `nixos` | `100.104.151.223` | `—` |

> 💡 O **Alfa** habilita `boot.binfmt.emulatedSystems = [ "aarch64-linux" ]` em [alfa/default.nix](modules/alfa/default.nix), permitindo avaliar e construir derivações ARM64 do **omega** localmente.

---

## 🗺️ Topologia & Fluxo de Rede

```mermaid
flowchart LR
  User(["🌐 Internet / Usuário"]) -->|"HTTPS :443 / :80"| Traefik["Traefik (omega)"]

  subgraph omega ["☁️ VPS omega (100.104.151.223)"]
    Traefik -->|"127.0.0.1"| WebApps["Glance · Gatus · Beszel · ntfy<br/>Vaultwarden · Forgejo · SearXNG<br/>Miniflux · Karakeep"]
    Traefik -->|"Podman 172.30.0.x"| NetServices["NetBird Server/UI · Technitium DNS"]
    OmegaPriv["🔒 Privado wt0<br/>Atuin :8889 · Syncthing :8384 · Harmonia :5000"]
  end

  subgraph alfa ["🖥️ Workstation Alfa (100.104.157.198)"]
    Immich["Immich :2283<br/>(ML Intel Arc B570)"]
    Llama["llama.cpp Vulkan<br/>:8080 (local) / :11434 (wt0)"]
    OpenWebUI["Open-WebUI :3080 (local)"]
    AlfaPriv["🔒 Privado wt0<br/>Harmonia :5000 · Beszel Agent :45876"]
  end

  Traefik -->|"Proxy via wt0 :2283"| Immich
  WebApps -.->|"Karakeep auto-tag via wt0 :11434"| Llama
  OpenWebUI -.->|"Busca web via HTTPS"| WebApps
```

---

## 🔗 Links dos Serviços Hospedados

### 🌐 Acesso Público (HTTPS via Traefik no `omega`)

Todos os serviços públicos respondem no domínio `darkgui.com.br` com certificado Let's Encrypt automático, compressão, headers de segurança, rate-limit e proteção Fail2ban (`traefik-auth`) configurados em [traefik.nix](modules/omega/services/traefik.nix).

#### 📊 Portais, Monitoramento & Alertas
| Serviço | Link Público | Healthcheck | Backend | Finalidade |
| :--- | :--- | :--- | :--- | :--- |
| **Glance** | https://home.darkgui.com.br | `/` | `omega` (`127.0.0.1:8091`) | Dashboard pessoal e portal central de serviços |
| **Gatus** | https://status.darkgui.com.br | `/` | `omega` (`127.0.0.1:3001`) | Status page e healthchecks com alertas no `ntfy` |
| **Beszel** | https://metrics.darkgui.com.br | `/api/health` | `omega` (`127.0.0.1:8090`) | Hub de métricas (CPU, GPU, disco, ZFS, Docker) |
| **ntfy** | https://ntfy.darkgui.com.br | `/v1/health` | `omega` (`127.0.0.1:2586`) | Servidor de notificações push (`infra-alerts`) |

#### 🧰 Produtividade, Código & Busca
| Serviço | Link Público | Healthcheck | Backend | Finalidade |
| :--- | :--- | :--- | :--- | :--- |
| **Vaultwarden** | https://vault.darkgui.com.br | `/alive` | `omega` (`127.0.0.1:8080`) | Cofre de senhas compatível com Bitwarden |
| **Forgejo** | https://git.darkgui.com.br | `/api/healthz` | `omega` (`127.0.0.1:3000`) | Servidor Git self-hosted + MariaDB + Runner CI |
| **SearXNG** | https://searxng.darkgui.com.br | `/healthz` | `omega` (`127.0.0.1:8888`) | Metabuscador privado (+ Valkey/Redis) |
| **Miniflux** | https://rss.darkgui.com.br | `/healthcheck` | `omega` (`127.0.0.1:8092`) | Leitor de feeds RSS (+ PostgreSQL local) |
| **Karakeep** | https://links.darkgui.com.br | `/` | `omega` (`127.0.0.1:3002`) | Bookmarks e read-later com auto-tag via `llama.cpp` |

#### 🌐 Rede, DNS & Mídia
| Serviço | Link Público | Backend | Finalidade |
| :--- | :--- | :--- | :--- |
| **NetBird** | https://netbird.darkgui.com.br | `omega` (Podman `172.30.0.2/3`) | Painel e coordenação da malha WireGuard (HTTP + gRPC) |
| **Technitium DNS** | https://dns.darkgui.com.br | `omega` (Podman `172.30.0.53:5380`) | Painel web do servidor DNS recursivo e bloqueio |
| **Immich** | https://photos.darkgui.com.br | **Alfa** (`100.104.157.198:2283`) | Galeria de fotos/vídeos com ML acelerado na Arc B570 |

---

### 🔒 Acesso Privado (Malha NetBird `wt0`)

Serviços expostos apenas na interface `wt0` (bloqueados para a internet pública pelo `nftables`):

#### No `omega` (`100.104.151.223`)
| Serviço | Endereço | Porta | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- |
| **Syncthing** | `http://100.104.151.223:8384` | `8384` (TCP) | Interface web de sincronização P2P com o Alfa | [syncthing.nix](modules/omega/services/syncthing.nix) |
| **Atuin Server** | `http://100.104.151.223:8889` | `8889` (TCP) | Sincronização criptografada de histórico do shell | [atuin.nix](modules/omega/services/atuin.nix) |
| **Harmonia** | `http://100.104.151.223:5000` | `5000` (TCP) | Cache binário Nix (`aarch64-linux`) | [harmonia.nix](modules/omega/services/harmonia.nix) |

#### No `Alfa` (`100.104.157.198`)
| Serviço | Endereço | Porta | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- |
| **Immich (direto)** | `http://100.104.157.198:2283` | `2283` (TCP) | Acesso direto pela VPN sem passar pelo Traefik | [immich.nix](modules/alfa/services/immich.nix) |
| **llama.cpp (proxy)** | `http://100.104.157.198:11434` | `11434` (TCP) | Proxy `systemd` para o `llama.cpp` (consumido pelo Karakeep) | [ai.nix](modules/alfa/services/ai.nix) |
| **Harmonia** | `http://100.104.157.198:5000` | `5000` (TCP) | Cache binário Nix (`x86_64-linux`) | [harmonia.nix](modules/alfa/services/harmonia.nix) |
| **Beszel Agent** | `100.104.157.198:45876` | `45876` (TCP) | Agente de métricas (GPU `intel_sysfs`, S.M.A.R.T., ZFS) | [monitoring.nix](modules/alfa/services/monitoring.nix) |

---

### 💻 Acesso Local (`localhost` no `Alfa`)

Serviços vinculados apenas a `127.0.0.1` ou portas locais da workstation:

| Serviço | Endereço | Finalidade | Módulo |
| :--- | :--- | :--- | :--- |
| **Open-WebUI** | `http://127.0.0.1:3080` | Interface web de chat para os modelos locais (+ busca via SearXNG) | [ai.nix](modules/alfa/services/ai.nix) |
| **llama.cpp** | `http://127.0.0.1:8080` | API compatível com OpenAI / servidor Vulkan multi-modelo | [ai.nix](modules/alfa/services/ai.nix) |
| **Syncthing (HM)** | Porta padrão local | Sincronização de arquivos do usuário `gui` | [network.nix](modules/roles/desktop/network.nix) |
| **Sunshine** | Portas padrão locais | Streaming de jogos com encoding VA-API | [streaming.nix](modules/alfa/services/streaming.nix) |

<details>
<summary>🤖 Presets de modelos configurados no <code>llama.cpp</code> (sob demanda via HuggingFace)</summary>

Configurados em [ai.nix](modules/alfa/services/ai.nix) com offloading Vulkan na Intel Arc B570 (`fit-target = 8500`, `ctx-size = 32768`, `flash-attn = on`):
- `qwen3-8b` (`Qwen/Qwen3-8B-GGUF`)
- `qwen2.5-coder-14b` (`bartowski/Qwen2.5-Coder-14B-Instruct-GGUF`)
- `qwen2.5-coder-7b`, `qwen2.5-coder-3b`, `qwen2.5-coder-1.5b` (`Qwen/Qwen2.5-Coder-*-Instruct-GGUF`)
- `qwen2.5-3b` (`Qwen/Qwen2.5-3B-Instruct-GGUF`)
- `deepseek-coder-1.3b` (`TheBloke/deepseek-coder-1.3b-instruct-GGUF`)
- `granite-code-3b` (`CastawayEGR/granite-3b-code-base-gguf`)
- `d1-omni-600M` (`LiquidAI/d1-omni-600M-GGUF`)

</details>

---

## 🧩 Arquitetura Dendritic

Todo arquivo `.nix` dentro de `modules/` (sem prefixo `_`) é auto-importado pelo `import-tree` como módulo `flake-parts`. A composição central em [hosts.nix](modules/flake/hosts.nix) une três camadas:

```text
common.{nixos,home}       ──┐
roles.<nome>.{nixos,home} ──┼──▶ hosts.<nome> ──▶ nixosConfigurations + deploy-rs
hosts.<nome>.{nixos,home} ──┘
```

### Camada `modules/common/` (todos os hosts)
| Módulo | Responsabilidade |
| :--- | :--- |
| `inventory.nix` | Chaves públicas SSH, IPs NetBird (`omega`, `alfa`), CIDR (`100.64.0.0/10`), chave Beszel e domínio `darkgui.com.br` |
| `base.nix` | Timezone `America/Bahia`, locale `pt_BR`, kit CLI base, journald 500M, `timesyncd`, `systemd-oomd` |
| `caches.nix` | Substituters core (`cache.nixos.org`, `nix-community`, `harmonia-alfa`, `harmonia-omega`) |
| `nix.nix` | Lix, `experimental-features`, `nh` (`clean` 8d/7), `nix-ld`, `sops/age`, `allowUnfree` |
| `security.nix` | OpenSSH hardenado (`PermitRootLogin = "no"`, só chave), Fail2ban, `sudo-rs` (`execWheelOnly`) |
| `services.nix` | Cliente NetBird, `nixos-git-sync` e base do firewall `nftables` |
| `shell.nix` | Atuin (sync via `omega`), Fish padrão, integração segura Bash→Fish, Starship (headless) e aliases |

### Camada `modules/roles/` (perfis reutilizáveis)
| Role | O que ativa |
| :--- | :--- |
| `desktop` | Interfaces Wayland/DEs, Stylix (Tokyo Night Moon), Noctalia, rede/Syncthing/LocalSend, Kitty, Zen Browser, Dolphin, mídia e apps sociais |
| `dev` | `direnv` + `nix-direnv`, `programs.mcp` (`mcp-nixos`), Zed (integrado ao `llama.cpp`), Antigravity, OpenCode, LM Studio, Godot e LSPs |
| `gaming` | Steam (Proton-GE + Proton-CachyOS), Gamescope, Gamemode, LatencyDevil, AAGL, MangoHud + MangoJuice |
| `docker` | Daemon Docker com `autoPrune` e rotação de logs |

> **Como adicionar um 3º host (ex.: notebook `beta`):**
> Crie `modules/beta/default.nix` definindo `hosts.beta = { system = "x86_64-linux"; homeUser = "gui"; roles = [ "desktop" "dev" ]; monitor = { ... }; ... };` — sem duplicar módulos de desktop ou editar `modules/common/`.

---

## 🎨 Desktop & Interfaces (Alfa)

O seletor único fica em [interfaces/default.nix](modules/roles/desktop/interfaces/default.nix) (`options.desktop`). Apenas a interface selecionada é ativada no build (sem dependências cruzadas no closure):

| Interface | Status | Display Manager / Sessão |
| :--- | :--- | :--- |
| **Umbriel (WM)** | ✅ **Ativo** | `noctalia-greeter` + Noctalia Shell (`noctalia.service`) |
| **Hyprland (WM)** | ⏸️ Disponível | `noctalia-greeter` + UWSM + Noctalia Shell |
| **Niri (WM)** | ⏸️ Disponível | `noctalia-greeter` + Noctalia Shell |
| **Mango (WM)** | ⏸️ Disponível | `noctalia-greeter` + Noctalia Shell |
| **KDE Plasma 6** | ⏸️ Disponível | `plasma-login-manager` |
| **GNOME** | ⏸️ Disponível | GDM |
| **COSMIC** | ⏸️ Disponível | `cosmic-greeter` |

---

## 🛠️ Destaques Técnicos por Host

### 🖥️ Alfa (Workstation `x86_64-linux`)
- **Kernel & Storage:** `linuxPackages_cachyos` + `zfs_cachyos` (`autoScrub`, `trim`, Sanoid em `zpool/home`, `httm`, ZED enviando alertas ao `ntfy`, ZFS ARC limitado entre `1 GiB` e `12 GiB`) + Lanzaboote (Secure Boot + UKI) + ZRAM `zstd` 40%.
- **CPU & Áudio:** `amd_pstate=active`, `scx_lavd --autopilot` (sem `ananicy-cpp`), `ntsync`, THP `defer+madvise`, BBR TCP e PipeWire low-latency (`quantum = 512`, `32..1024`).
- **GPU Intel Arc B570 (`xe`):** `chaotic.mesa-git` (64/32-bit), **LACT**, VA-API `iHD` zero-copy no MPV, VPL, Intel Compute Runtime e `xe.enable_dsb=0`.

### ☁️ omega (VPS `aarch64-linux`)
- **Disco & Sistema:** particionamento declarativo via **Disko** (`/boot` vfat `0077` + `/` ext4 `noatime`), `nix.optimise` diário às `03:45`, ZRAM `zstd` 50% e tuning BBR TCP.
- **Containers:** Podman + `virtualisation.oci-containers` (`dockerCompat` + `podman-auto-update.timer` diário com alerta `OnFailure`).

---

## 🔐 Segurança, Firewall & Backups

- **Acesso & Autenticação:** `sudo-rs` (`execWheelOnly`), OpenSSH apenas por chave pública (`PermitRootLogin = "no"`, `MaxAuthTries = 3`) e Fail2ban com `ignoreIP` na malha NetBird (`100.64.0.0/10`).
- **Segredos (`sops-nix` + `age`):** armazenados em `secrets/alfa.yaml` e `secrets/omega.yaml` conforme `.sops.yaml` (`omega` não descriptografa segredos do `Alfa`).
- **Firewall `omega`:** apenas `22`, `80`, `443`, `222` (Git SSH) e `3478/udp` (STUN) ficam públicos; serviços de gerência, DNS, Harmonia (`5000`), Atuin (`8889`) e Syncthing (`8384`/`22000`/`21027`) ficam restritos à `wt0`.
- **Backups (`omega`):**
  - Rotinas automatizadas para **Proton Drive** e **Dropbox** (Forgejo, Vaultwarden, dump PostgreSQL do `Atuin`, NetBird e Technitium DNS).
  - **Restic** deduplicado/criptografado (`restic-backups-proton` às `05:00`) para `proton:backups-restic`.
  - Falhas disparam `backup-failure-notify@.service` diretamente para o **ntfy** (`infra-alerts`).

---

## 📦 Estrutura do Repositório

<details>
<summary>Expandir árvore completa de arquivos</summary>

```text
/etc/nixos/
├── .sops.yaml                          # Regras de criação e chaves age do SOPS
├── flake.lock
├── flake.nix                           # GERADO — não edite; `nix run .#write-flake` regenera
├── secrets/
│   ├── alfa.yaml                       # Segredos criptografados do Alfa
│   └── omega.yaml                      # Segredos criptografados do omega
└── modules/                            # Padrão dendritic (auto-import via import-tree)
    ├── flake/
    │   ├── inputs.nix                  # flake-file, inputs, treefmt, git-hooks e devShell
    │   ├── hosts.nix                   # options.{common,roles,hosts}, nixosConfigurations e deploy-rs
    │   └── topology.nix                # nix-topology (diagramas automáticos)
    ├── common/
    │   ├── inventory.nix               # Chaves SSH, IPs NetBird, CIDR e domínio
    │   ├── base.nix                    # Timezone, locale, CLI base, journald, oomd
    │   ├── caches.nix                  # Substituters core e desktop
    │   ├── nix.nix                     # Lix, nh, nom, nvd, sops/age, allowUnfree
    │   ├── security.nix                # OpenSSH, Fail2ban, sudo-rs
    │   ├── services.nix                # NetBird, nixos-git-sync, nftables base
    │   └── shell.nix                   # Atuin, Fish, Bash->Fish, Starship, aliases
    ├── roles/
    │   ├── desktop/
    │   │   ├── network.nix             # NetworkManager, NetBird UI, firewall, LocalSend, Syncthing HM
    │   │   ├── theme/                  # Stylix, fontes e paleta Tokyo Night Moon
    │   │   ├── interfaces/             # Seletor `desktop`, Noctalia e WMs/DEs
    │   │   └── apps/                   # CLI, Dolphin, Kitty, Media, Social, Zen Browser
    │   ├── dev/default.nix             # direnv, MCP, Zed, Antigravity, OpenCode, Godot, LSPs
    │   ├── gaming/                     # Steam, Gamescope, Gamemode, MangoHud
    │   └── docker/default.nix          # Docker daemon
    ├── alfa/
    │   ├── default.nix                 # Identidade Alfa, roles, monitor, usuário `gui`
    │   ├── sops.nix                    # sops-nix no Alfa
    │   ├── hardware/                   # _hardware-configuration, boot, storage, gpu, audio, peripherals, tuning
    │   └── services/                   # ai, containers, harmonia, immich, monitoring, streaming, virtualization
    └── omega/
        ├── default.nix                 # Identidade omega, boot, ZRAM, nix.optimise, alerta ntfy
        ├── _hardware-configuration.nix
        ├── _disk-config.nix            # Disko
        ├── firewall.nix                # Regras públicas + wt0
        ├── packages.nix                # CLI extras do servidor
        ├── self-host.nix               # Sysctl BBR/forwarding e ZRAM
        ├── sops.nix                    # sops-nix no omega
        └── services/                   # atuin, beszel, forgejo, gatus, glance, harmonia, karakeep,
                                        # miniflux, netbird, ntfy, podman, restic, searxng,
                                        # syncthing, traefik, vaultwarden
```

</details>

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

### Flake, Limpeza & Diagnóstico
```bash
nix run .#write-flake                        # Regenera flake.nix após editar inputs.nix (atalho: flakeadd)
nix flake update <input>                     # Atualiza apenas um input específico
nh clean --keep-since 8d --keep 7            # Limpa gerações antigas
kerver                                       # Diagnóstico de kernel, CPU e scheduler (Alfa)
topmem                                       # Processos por uso de memória (Alfa)
noctalia config validate ~/.config/noctalia/config.toml
umbriel config validate -c ~/.config/umbriel/config.toml
```

---

## 📋 Inputs do Flake

> `flake.nix` é gerado automaticamente a partir de [inputs.nix](modules/flake/inputs.nix).

| Input | Consumido em | Uso |
| :--- | :--- | :--- |
| `nixpkgs` (unstable) | `modules/flake/hosts.nix` | Canal principal (segue `chaotic`) |
| `chaotic` (nyx) | `modules/alfa/default.nix` | Kernel CachyOS, ZFS CachyOS, Mesa-git, Proton-CachyOS |
| `home-manager` | `modules/flake/hosts.nix` | Gestão declarativa do usuário (`gui`) |
| `nix-index-database` | `modules/roles/desktop/apps/cli.nix` | Índice pré-gerado do nixpkgs + `comma` (`,`) |
| `disko` | `modules/omega/default.nix` | Particionamento declarativo do `omega` |
| `deploy-rs` | `modules/flake/hosts.nix` | Deploy remoto multi-host com `magicRollback` |
| `sops-nix` | `modules/flake/hosts.nix` | Segredos criptografados com `age` |
| `lanzaboote` | `modules/alfa/hardware/boot.nix` | Secure Boot com `systemd-boot` + UKI |
| `flake-parts` / `flake-file` / `import-tree` | `modules/flake/` | Arquitetura dendritic e geração do `flake.nix` |
| `treefmt-nix` / `git-hooks` | `modules/flake/inputs.nix` | Formatação (`nixfmt` + `deadnix`) e pre-commit (`statix`) |
| `nix-topology` | `modules/flake/topology.nix` | Diagramas automáticos da infraestrutura |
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
