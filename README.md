<div align="center">

# ❄️ NixConfig

**Configuração NixOS — Desktop `Alfa` + VPS `darkgui-vps`**

Desde 22/07/2025

[![NixOS](https://img.shields.io/badge/NixOS-25.11-blue?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![Flakes](https://img.shields.io/badge/Flakes-enabled-7c3aed?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)]()

</div>

---

## 🖥️ Hosts

| Host | Arquitetura | Função | Kernel |
|------|------------|--------|--------|
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming | CachyOS LTO (custom v3) |
| **darkgui-vps** | `aarch64-linux` | VPS Headless (serviços + exit node) | padrão |

---

## 🎯 Desktop — Alfa

### Interfaces

| Interface | Status |
|-----------|--------|
| **KDE Plasma 6** | ✅ Ativo |
| GNOME | ⏸️ Comentado |
| Cosmic | ⏸️ Comentado |
| Niri (WM) | ⏸️ Comentado |
| Mango (WM) | ⏸️ Comentado |

### 🎮 Gaming
Steam + Millennium, Heroic, Prism Launcher, Ryubing, MangoHud, Wine, Proton (CachyOS + DW), LSFG-VK, AAGL (Genshin, HSR), GameMode, GPU Screen Recorder, Sunshine

### 🤖 AI / Agentes
**Hermes Agent** (Nous Research) — modelo `opencode/deepseek-v4-flash-free`, secrets gerenciados via **sops-nix** + **git-crypt**, personalidade `kawaii` ✨

Ollama / LM Studio (disponíveis)

### 🌐 Rede & Mesh
Tailscale (exit node LAN), NetBird, ZeroTier, Cloudflared, Hamachi

### 🛠️ Otimizações
- Kernel CachyOS LTO (v3) com patches NVIDIA
- BBR TCP, Zram (zstd, 40%), earlyOOM, Preload-ng
- PipeWire + WirePlumber
- NVIDIA legacy 580 (runtime PM, PTB)
- LACT, OpenRGB, Ccache

---

## ☁️ VPS — darkgui-vps

### Serviços
- Docker com IPv6
- Tailscale (exit node)
- Self-hosted via Docker (portas 80→8000, 53→5300 via NAT)
- Firewall com regras customizadas

---

## 🔐 Secrets

Dupla camada de proteção:

| Camada | Ferramenta | O que protege |
|--------|-----------|---------------|
| 1ª | **sops-nix** (age) | Conteúdo do arquivo criptografado |
| 2ª | **git-crypt** | Arquivo inteiro no git |

Chave pública age: `age1kcp7...`

---

## 📦 Estrutura

```
/etc/nixos/
├── flake.nix                     # Entrada principal — 2 hosts + home-manager
├── .sops.yaml                    # Config de encriptação sops
├── .gitattributes                # Git-crypt: secrets/* criptografado
├── secrets/
│   └── hermes.yaml               # 🔒 Chaves de API (sops + git-crypt)
├── hosts/
│   ├── Alfa/                     # 🖥️ Desktop
│   │   ├── configuration.nix
│   │   ├── home.nix
│   │   ├── hardware-configuration.nix
│   │   └── conf/
│   │       ├── GM/               # NixOS modules
│   │       │   ├── configs/      # Sistema, NVIDIA, patches, self-host
│   │       │   ├── DE/           # KDE, GNOME, Cosmic + WMs
│   │       │   └── Pkgs/         # Steam, Hermes, pacotes
│   │       └── HM/               # Home Manager
│   └── darkgui-vps/              # ☁️ Servidor
│       ├── configuration.nix
│       ├── disk-config.nix       # Disko
│       ├── vars.nix              # Variáveis sensíveis
│       └── config/
└── mods/
    ├── nixos/                    # Módulos NixOS compartilhados
    │   ├── nixos.nix
    │   └── tailscale/
    └── home/                     # Módulos Home Manager
        ├── home.nix
        ├── kitty/
        └── mango/
```

---

## 🚀 Comandos Rápidos

```bash
# Rebuild (Alfa) — nh gerencia sudo automaticamente
nh os switch

# Rebuild (darkgui-vps)
nh os switch . -H darkgui-vps

# Atualizar inputs
nh flake update

# Limpar cache (manter últimos 3 gens + 4 dias)
nh clean --keep-since 4d --keep 3

# Git-crypt (desbloquear repo)
git-crypt unlock ~/caminho/da/chave

# Editar secrets
nh shell nixpkgs#sops sops secrets/hermes.yaml
```

---

## 📋 Inputs do Flake

| Input | Uso |
|-------|-----|
| `nixpkgs` (unstable) | Canal principal |
| `chaotic` | Overlay de pacotes |
| `home-manager` | Gestão de usuário |
| `disko` | Particionamento declarativo |
| `sops-nix` | Secrets management |
| `hermes-agent` | AI agent (Nous Research) |
| `aagl` | Launcher de jogos anime |
| `niri` / `mangowm` | Wayland compositors |
| `jovian` | Steam Deck / otimizações |
| `zen-browser` | Navegador web |
| `thou-pkgs` | Kernels CachyOS + Proton |
| `millennium` | Customização Steam |

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
