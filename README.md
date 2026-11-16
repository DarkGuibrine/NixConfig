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

| Host | Arquitetura | Função | Usuário | IP NetBird (`wt0`) | Roles Ativos | Definição |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming / IA | `gui` | `100.104.157.198` | `desktop`, `dev`, `gaming`, `docker` | [alfa/default.nix](modules/alfa/default.nix) |
| **omega** | `aarch64-linux` | VPS Headless (Serviços nativos + Podman) | `nixos` | `100.104.151.223` | `—` | [omega/default.nix](modules/omega/default.nix) |

> 💡 O **Alfa** habilita `boot.binfmt.emulatedSystems = [ "aarch64-linux" ]` em [alfa/default.nix](modules/alfa/default.nix), permitindo avaliar e construir derivações ARM64 do **omega** localmente.

---

## 🔗 Links dos Serviços Hospedados

### 🌐 Acesso HTTPS via Traefik no `omega`

Todos os serviços web respondem no domínio `darkgui.com.br` com certificado Let's Encrypt automático, TLS mínimo 1.2 (`sniStrict`), compressão, headers de segurança, rate-limit, rotação diária de logs (`logrotate`) e proteção Fail2ban (`traefik-auth`) configurados em [traefik.nix](modules/omega/services/traefik.nix). Serviços internos e administrativos usam o middleware `wt0-only` (`ipAllowList` restrito à malha NetBird `100.64.0.0/10` e loopback).

#### 📊 Portais, Monitoramento & Alertas
| Serviço | Link HTTPS | Escopo | Healthcheck | Backend | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Glance** | https://home.darkgui.com.br | Público | `/` | `omega` (`127.0.0.1:8091`) | Dashboard pessoal e portal central de serviços | [glance.nix](modules/omega/services/glance.nix) |
| **Gatus** | https://status.darkgui.com.br | Público | `/` | `omega` (`127.0.0.1:3001`) | Status page e healthchecks com alertas no `ntfy` | [gatus.nix](modules/omega/services/gatus.nix) |
| **Beszel** | https://metrics.darkgui.com.br | 🔒 `wt0-only` | `/api/health` | `omega` (`127.0.0.1:8090`) | Hub de métricas (CPU, GPU, disco, ZFS, Docker) | [beszel.nix](modules/omega/services/beszel.nix) |
| **ntfy** | https://ntfy.darkgui.com.br | 🔒 `wt0-only` | `/v1/health` | `omega` (`127.0.0.1:2586`) | Servidor de notificações push (`infra-alerts`) | [ntfy.nix](modules/omega/services/ntfy.nix) |

#### 🧰 Produtividade, Código & Busca
| Serviço | Link HTTPS | Escopo | Healthcheck | Backend | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Vaultwarden** | https://vault.darkgui.com.br | Público (`/admin` 🔒 `wt0-only`) | `/alive` | `omega` (`127.0.0.1:8080`) | Cofre de senhas compatível com Bitwarden | [vaultwarden.nix](modules/omega/services/vaultwarden.nix) |
| **Forgejo** | https://git.darkgui.com.br | Público | `/api/healthz` | `omega` (`127.0.0.1:3000`) | Servidor Git self-hosted + MariaDB + Runner CI | [forgejo.nix](modules/omega/services/forgejo.nix) |
| **SearXNG** | https://searxng.darkgui.com.br | 🔒 `wt0-only` | `/healthz` | `omega` (`127.0.0.1:8888`) | Metabuscador privado (+ Valkey/Redis) | [searxng.nix](modules/omega/services/searxng.nix) |
| **Miniflux** | https://rss.darkgui.com.br | Público | `/healthcheck` | `omega` (`127.0.0.1:8092`) | Leitor de feeds RSS (+ PostgreSQL local) | [miniflux.nix](modules/omega/services/miniflux.nix) |
| **Karakeep** | https://links.darkgui.com.br | Público | `/` | `omega` (`127.0.0.1:3002`) | Bookmarks e read-later com auto-tag via `llama.cpp` | [karakeep.nix](modules/omega/services/karakeep.nix) |

#### 🌐 Rede, DNS & Mídia
| Serviço | Link HTTPS | Escopo | Backend | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **NetBird** | https://netbird.darkgui.com.br | Público | `omega` (Podman `172.30.0.2/3`) | Painel e coordenação da malha WireGuard (HTTP + gRPC) | [netbird.nix](modules/omega/services/netbird.nix) |
| **Technitium DNS** | https://dns.darkgui.com.br | 🔒 `wt0-only` | `omega` (Podman `172.30.0.53:5380`) | Painel web, DoH (`/dns-query`), bloqueio e Split-Horizon DNS | [technitium.nix](modules/omega/services/technitium.nix) |
| **Immich** | https://photos.darkgui.com.br | Público | **Alfa** (`100.104.157.198:2283`) | Galeria de fotos/vídeos com ML acelerado na Arc B570 | [immich.nix](modules/alfa/services/immich.nix) |

---

### 🔒 Acesso Privado (Malha NetBird `wt0`)

Serviços expostos apenas na interface `wt0` (bloqueados para a internet pública pelo `nftables`):

#### No `omega` (`100.104.151.223`)
| Serviço | Endereço | Porta | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- |
| **Syncthing** | `http://100.104.151.223:8384` | `8384` (TCP) | Interface web de sincronização P2P com o Alfa | [syncthing.nix](modules/omega/services/syncthing.nix) |
| **Atuin Server** | `http://100.104.151.223:8889` | `8889` (TCP) | Sincronização criptografada de histórico do shell | [atuin.nix](modules/omega/services/atuin.nix) |
| **Harmonia** *(desativado)* | `http://100.104.151.223:5000` | `5000` (TCP) | Cache binário Nix (`aarch64-linux`, desativado) | [harmonia.nix](modules/omega/services/harmonia.nix) |

#### No `Alfa` (`100.104.157.198`)
| Serviço | Endereço | Porta | Finalidade | Módulo |
| :--- | :--- | :--- | :--- | :--- |
| **Immich (direto)** | `http://100.104.157.198:2283` | `2283` (TCP) | Acesso direto pela VPN sem passar pelo Traefik | [immich.nix](modules/alfa/services/immich.nix) |
| **llama.cpp (proxy)** | `http://100.104.157.198:11434` | `11434` (TCP) | Proxy `systemd` para o `llama.cpp` (consumido pelo Karakeep) | [ai.nix](modules/alfa/services/ai.nix) |
| **Harmonia** *(desativado)* | `http://100.104.157.198:5000` | `5000` (TCP) | Cache binário Nix (`x86_64-linux`, desativado) | [harmonia.nix](modules/alfa/services/harmonia.nix) |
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

Configurados em [ai.nix](modules/alfa/services/ai.nix) com offloading Vulkan na Intel Arc B570 (`fit = on`, `fit-target = 1280`, `ctx-size = 32768`, `flash-attn = on`, `jinja`, `reasoning-format = deepseek`):
- **Uso geral & Agentes:** `qwen3.5-9b` (`unsloth/Qwen3.5-9B-GGUF`), `qwen3-14b` (`bartowski/Qwen_Qwen3-14B-GGUF`), `qwen3-8b` (`Qwen/Qwen3-8B-GGUF`), `qwen3.5-4b` (`unsloth/Qwen3.5-4B-GGUF`)
- **Coding & Arquitetura:** `qwen3-coder-30b-a3b` (`ggml-org/Qwen3-Coder-30B-A3B-Instruct-GGUF`, MoE híbrido), `qwen2.5-coder-14b` (`bartowski/Qwen2.5-Coder-14B-Instruct-GGUF`), `qwen2.5-coder-7b`, `qwen2.5-coder-3b`, `qwen2.5-coder-1.5b` (`Qwen/Qwen2.5-Coder-*-Instruct-GGUF`) com `spec-type = ngram-mod`
- **Raciocínio Profundo:** `deepseek-r1-8b` (`bartowski/deepseek-ai_DeepSeek-R1-0528-Qwen3-8B-GGUF`)
- **Multimodal & Escrita PT-BR:** `gemma4-12b` (`ggml-org/gemma-4-12B-it-GGUF`), `gemma4-e4b` (`ggml-org/gemma-4-E4B-it-GGUF`)
- **Embeddings & RAG:** `qwen3-embedding-0.6b` (`Qwen/Qwen3-Embedding-0.6B-GGUF`)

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
| [inventory.nix](modules/common/inventory.nix) | Chaves públicas SSH, IPs NetBird (`omega`, `alfa`), CIDR (`100.64.0.0/10`), chave Beszel e domínio `darkgui.com.br` |
| [base.nix](modules/common/base.nix) | Timezone `America/Bahia`, locale `pt_BR`, kit CLI base, journald 500M, `timesyncd`, `systemd-oomd` |
| [caches.nix](modules/common/caches.nix) | Substituters core (`cache.nixos.org`, `nix-community`; `harmonia-*` desativados) |
| [nix.nix](modules/common/nix.nix) | Lix, `experimental-features`, `nh` (`clean` 8d/7), `nix-ld`, `sops/age`, `allowUnfree` |
| [security.nix](modules/common/security.nix) | OpenSSH hardenado (`PermitRootLogin = "no"`, só chave), Fail2ban, `sudo-rs` (`execWheelOnly`) |
| [services.nix](modules/common/services.nix) | Cliente NetBird, `nixos-git-sync` e base do firewall `nftables` |
| [shell.nix](modules/common/shell.nix) | Atuin (sync via `omega`), Fish padrão, integração segura Bash→Fish, Starship (headless) e aliases |

### Camada `modules/roles/` (perfis reutilizáveis)
| Role | O que ativa | Módulos principais |
| :--- | :--- | :--- |
| `desktop` | Interfaces Wayland/DEs, Stylix (Tokyo Night Moon), Noctalia, rede/Syncthing/LocalSend e apps | [network.nix](modules/roles/desktop/network.nix), [theme/default.nix](modules/roles/desktop/theme/default.nix), [interfaces/default.nix](modules/roles/desktop/interfaces/default.nix), [apps/cli.nix](modules/roles/desktop/apps/cli.nix), [apps/zen.nix](modules/roles/desktop/apps/zen.nix) |
| `dev` | `direnv` + `nix-direnv`, `programs.mcp`, Zed (`llama.cpp`), Antigravity, OpenCode, LM Studio, Godot e LSPs | [dev/default.nix](modules/roles/dev/default.nix) |
| `gaming` | Steam (Proton-GE + Proton-CachyOS), Gamescope, Gamemode, LatencyDevil, AAGL, MangoHud + MangoJuice | [gaming/default.nix](modules/roles/gaming/default.nix), [mangohud.nix](modules/roles/gaming/mangohud.nix) |
| `docker` | Daemon Docker com `autoPrune` e rotação de logs | [docker/default.nix](modules/roles/docker/default.nix) |

> **Como adicionar um 3º host (ex.: notebook `beta`):**
> Crie `modules/beta/default.nix` definindo `hosts.beta = { system = "x86_64-linux"; homeUser = "gui"; roles = [ "desktop" "dev" ]; monitor = { ... }; ... };` — sem duplicar módulos de desktop ou editar `modules/common/`.

---

## 🎨 Desktop & Interfaces (Alfa)

O seletor único fica em [interfaces/default.nix](modules/roles/desktop/interfaces/default.nix) (`options.desktop`). Apenas a interface selecionada é ativada no build (sem dependências cruzadas no closure):

| Interface | Status | Display Manager / Sessão | Módulo |
| :--- | :--- | :--- | :--- |
| **Umbriel (WM)** | ✅ **Ativo** | `noctalia-greeter` + [Noctalia Shell](modules/roles/desktop/interfaces/noctalia.nix) (`noctalia.service`) | [umbriel.nix](modules/roles/desktop/interfaces/umbriel.nix) |
| **Hyprland (WM)** | ⏸️ Disponível | `noctalia-greeter` + UWSM + Noctalia Shell | [hyprland.nix](modules/roles/desktop/interfaces/hyprland.nix) |
| **Niri (WM)** | ⏸️ Disponível | `noctalia-greeter` + Noctalia Shell | [niri.nix](modules/roles/desktop/interfaces/niri.nix) |
| **Mango (WM)** | ⏸️ Disponível | `noctalia-greeter` + Noctalia Shell | [mango.nix](modules/roles/desktop/interfaces/mango.nix) |
| **KDE Plasma 6** | ⏸️ Disponível | `plasma-login-manager` | [kde.nix](modules/roles/desktop/interfaces/kde.nix) |
| **GNOME** | ⏸️ Disponível | GDM | [gnome.nix](modules/roles/desktop/interfaces/gnome.nix) |
| **COSMIC** | ⏸️ Disponível | `cosmic-greeter` | [cosmic.nix](modules/roles/desktop/interfaces/cosmic.nix) |

---

## 🛠️ Destaques Técnicos por Host

### 🖥️ Alfa (Workstation `x86_64-linux`)
- **Kernel & Boot:** `linuxPackages_cachyos` + Lanzaboote (Secure Boot + UKI) em [boot.nix](modules/alfa/hardware/boot.nix).
- **Storage:** `zfs_cachyos` (`autoScrub`, `trim`, Sanoid em `zpool/home`, `httm`, ZED alertando no `ntfy`, ZFS ARC limitado entre `1 GiB` e `12 GiB`) + ZRAM `zstd` 40% em [storage.nix](modules/alfa/hardware/storage.nix).
- **CPU & Áudio:** `amd_pstate=active`, `scx_lavd --autopilot` (sem `ananicy-cpp`), `ntsync`, THP `defer+madvise`, BBR TCP em [tuning.nix](modules/alfa/hardware/tuning.nix) e PipeWire low-latency (`quantum = 512`, `32..1024`) em [audio.nix](modules/alfa/hardware/audio.nix).
- **GPU Intel Arc B570 (`xe`):** `chaotic.mesa-git` (64/32-bit), **LACT**, VA-API `iHD` zero-copy no MPV, VPL, Intel Compute Runtime e `xe.enable_dsb=0` em [gpu.nix](modules/alfa/hardware/gpu.nix).

### ☁️ omega (VPS `aarch64-linux`)
- **Disco & Sistema:** particionamento declarativo via **Disko** (`/boot` vfat `0077` + `/` ext4 `noatime`) em [_disk-config.nix](modules/omega/_disk-config.nix), `nix.optimise` diário às `03:45` e ZRAM `zstd` 50% em [omega/default.nix](modules/omega/default.nix) + tuning BBR TCP em [self-host.nix](modules/omega/self-host.nix).
- **Containers:** Podman + `virtualisation.oci-containers` (`dockerCompat` + `podman-auto-update.timer` diário com alerta `OnFailure`) em [podman.nix](modules/omega/services/podman.nix).

---

## 🔐 Segurança, Firewall & Backups

- **Acesso & Autenticação:** `sudo-rs` (`execWheelOnly`), OpenSSH apenas por chave pública (`PermitRootLogin = "no"`, `MaxAuthTries = 3`, sem TCP/Agent forwarding) e Fail2ban com `ignoreIP` na malha NetBird (`100.64.0.0/10`) em [security.nix](modules/common/security.nix).
- **Rede & DNS:** `systemd-resolved` + NetworkManager (`dns = "systemd-resolved"`) em [services.nix](modules/common/services.nix), `services.netbird.useRoutingFeatures` por host e firewall granular em `wt0` no `Alfa` ([network.nix](modules/roles/desktop/network.nix)).
- **Segredos (`sops-nix` + `age`):** configurados via [.sops.yaml](.sops.yaml), [alfa/sops.nix](modules/alfa/sops.nix) e [omega/sops.nix](modules/omega/sops.nix) (`omega` não descriptografa segredos do `Alfa`).
- **Firewall `omega`:** configurado em [firewall.nix](modules/omega/firewall.nix) — apenas `22`, `80`, `443`, `222` (Git SSH) e `3478/udp` (STUN) ficam públicos; a tabela `omega-dns-isolation` (`nftables`) bloqueia acessos externos ao container Technitium (`172.30.0.53`) antes do DNAT do Podman; serviços de gerência, DNS, Harmonia (`5000`), Atuin (`8889`) e Syncthing (`8384`/`22000`/`21027`) ficam restritos à `wt0`.
- **Backups (`omega`):**
  - Rotinas automatizadas criptografadas com **`age`** (`.tar.gz.age`) para **Proton Drive** e **Dropbox** ([_dropbox-backup.nix](modules/omega/services/_dropbox-backup.nix), [vaultwarden.nix](modules/omega/services/vaultwarden.nix), [netbird.nix](modules/omega/services/netbird.nix)) e **Proton Drive** ([forgejo.nix](modules/omega/services/forgejo.nix)).
  - **Restic** deduplicado/criptografado (`restic-backups-proton` às `05:00`, incluindo Vaultwarden completo, dumps PostgreSQL Atuin/Miniflux, Karakeep, NetBird, Technitium e Traefik) em [restic.nix](modules/omega/services/restic.nix).
  - Falhas disparam `backup-failure-notify@.service` ([omega/default.nix](modules/omega/default.nix)) diretamente para o **ntfy** (`infra-alerts`).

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
                                        # syncthing, technitium, traefik, vaultwarden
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

> [flake.nix](flake.nix) é gerado automaticamente a partir de [inputs.nix](modules/flake/inputs.nix).

| Input | Consumido em | Uso |
| :--- | :--- | :--- |
| `nixpkgs` (unstable) | [hosts.nix](modules/flake/hosts.nix) | Canal principal (segue `chaotic`) |
| `chaotic` (nyx) | [alfa/default.nix](modules/alfa/default.nix) | Kernel CachyOS, ZFS CachyOS, Mesa-git, Proton-CachyOS |
| `home-manager` | [hosts.nix](modules/flake/hosts.nix) | Gestão declarativa do usuário (`gui`) |
| `nix-index-database` | [cli.nix](modules/roles/desktop/apps/cli.nix) | Índice pré-gerado do nixpkgs + `comma` (`,`) |
| `disko` | [omega/default.nix](modules/omega/default.nix) | Particionamento declarativo do `omega` |
| `deploy-rs` | [hosts.nix](modules/flake/hosts.nix) | Deploy remoto multi-host com `magicRollback` |
| `sops-nix` | [hosts.nix](modules/flake/hosts.nix) | Segredos criptografados com `age` |
| `lanzaboote` | [boot.nix](modules/alfa/hardware/boot.nix) | Secure Boot com `systemd-boot` + UKI |
| `flake-parts` / `flake-file` / `import-tree` | [inputs.nix](modules/flake/inputs.nix) | Arquitetura dendritic e geração do `flake.nix` |
| `treefmt-nix` / `git-hooks` | [inputs.nix](modules/flake/inputs.nix) | Formatação (`nixfmt` + `deadnix`) e pre-commit (`statix`) |
| `nix-topology` | [topology.nix](modules/flake/topology.nix) | Diagramas automáticos da infraestrutura |
| `stylix` | [theme/default.nix](modules/roles/desktop/theme/default.nix) | Temas Base16, fontes, ícones e cursores |
| `noctalia` / `noctalia-greeter` | [noctalia.nix](modules/roles/desktop/interfaces/noctalia.nix) | Shell Wayland e Display Manager (`greetd`) |
| `umbriel` / `niri` / `mangowm` | [interfaces/](modules/roles/desktop/interfaces/default.nix) | Compositores Wayland |
| `aagl` / `latencydevil` / `optiscaler-client` | [gaming/default.nix](modules/roles/gaming/default.nix) | Gaming e baixa latência |
| `nixcord` / `zen-browser` | [social.nix](modules/roles/desktop/apps/social.nix), [zen.nix](modules/roles/desktop/apps/zen.nix) | Equibop/Discord e Zen Browser |
| `antigravity-nix` | [dev/default.nix](modules/roles/dev/default.nix) | Google Antigravity App, IDE e CLI (`agy`) |

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
