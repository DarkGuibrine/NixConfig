<div align="center">

# ❄️ NixConfig

**Configuração NixOS — Desktop `Alfa` + VPS `darkgui-vps`**

Desde 22/07/2025

[![NixOS](https://img.shields.io/badge/NixOS-26.11-blue?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![Flakes](https://img.shields.io/badge/Flakes-enabled-7c3aed?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)]()

</div>

---

## 🖥️ Hosts

| Host | Arquitetura | Função | Kernel |
|------|------------|--------|--------|
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming | CachyOS LTO |
| **darkgui-vps** | `aarch64-linux` | VPS Headless (serviços + exit node) | padrão |

---

## 🎯 Desktop — Alfa

### Interfaces

| Interface | Status |
|-----------|--------|
| **Niri (WM)** | ✅ Ativo |
| KDE Plasma 6 | ⏸️ Comentado |
| GNOME | ⏸️ Comentado |
| Cosmic | ⏸️ Comentado |
| Sinty | ⏸️ Comentado |
| Mango (WM) | ⏸️ Comentado |
| Noctalia (WM) | ⏸️ Comentado |
| DMs | ⏸️ Comentado |

> Troque a interface ativa em `conf/GM/DE/impde.nix`. Apenas a selecionada é importada (sem dependências extras).

### 🛠️ Otimizações
- Kernel CachyOS LTO (ZFS, patches NVIDIA)
- BBR TCP, Zram (zstd, 40%), systemd-oomd, `vm.min_free_kbytes`
- PipeWire + WirePlumber
- NVIDIA legacy 580 (runtime PM, PTB)
- LACT, OpenRGB, Ccache
- nix-ld, AppImage, Flatpak

---

## ☁️ VPS — darkgui-vps

### Serviços
- Docker com IPv6
- Netbird (exit node e proxy reverso)
- Self-hosted via Docker (portas 80→8000, 53→5300 via NAT)
- Firewall com regras customizadas

---

## 📦 Estrutura

```
/etc/nixos/
├── flake.lock
├── flake.nix                       # Entrada principal do flake
├── flakeModules/
│   └── nixos.nix                   # Helper p/ criar hosts (mkNixosHost)
├── hosts/
│   ├── Alfa/                       # 🖥️ Desktop
│   │   ├── flake-module.nix        # Registro do host no flake
│   │   ├── configuration.nix       # Config principal do PC
│   │   ├── hardware-configuration.nix # Gerado automaticamente
│   │   ├── home.nix                # Config principal do Home-Manager
│   │   ├── conf/
│   │   │   ├── monochrome.yaml     # Tema do Stylix
│   │   │   ├── tokyo-night.yaml    # Tema do Stylix
│   │   │   └── GM/
│   │   │       ├── imp.nix             # Import geral do GM
│   │   │       ├── configs/
│   │   │       │   ├── cfsystem.nix    # Configurações gerais do sistema
│   │   │       │   ├── imp.nix         # Import das coisas do configs
│   │   │       │   ├── nixhelper.nix   # Ajustes e patches pro nix
│   │   │       │   ├── gpu.nix         # Driver gráfico (Intel Arc B570)
│   │   │       │   ├── ollama.nix
│   │   │       │   ├── patchs.nix      # Patches p/ jogos e otimizações
│   │   │       │   ├── self-host.nix   # Configurações p/ coisas self-host
│   │   │       │   └── stylix.nix      # Tema/cores (Stylix)
│   │   │       ├── DE/
│   │   │       │   ├── impde.nix       # Import da DE/WM ativa (seletor)
│   │   │       │   ├── cosmic.nix
│   │   │       │   ├── dms.nix
│   │   │       │   ├── gnome.nix
│   │   │       │   ├── kde.nix
│   │   │       │   ├── mango.nix
│   │   │       │   ├── niri.nix
│   │   │       │   ├── noctalia.nix
│   │   │       │   └── sinty.nix
│   │   │       └── Pkgs/
│   │   │           ├── imp_pkgs.nix    # Import dos pkgs
│   │   │           ├── pkgsconfig.nix  # Config de alguns pacotes
│   │   │           ├── pkgs.nix        # Pacotes instalados no sistema
│   │   │           ├── proxmox.nix
│   │   │           ├── steam.nix
│   │   │           └── thunar.nix
│   │   └── HM/
│   │       ├── imp.nix             # Import geral do HM
│   │       ├── configs/
│   │       │   └── cfhome.nix      # Config do Home-Manager
│   │       ├── DE/
│   │       │   ├── niri.nix
│   │       │   └── noctalia.nix
│   │       └── pkgs/
│   │           └── pkgs.nix        # Pacotes do Home-Manager
│   └── darkgui-vps/                # ☁️ VPS
│       ├── flake-module.nix        # Registro do host no flake
│       ├── configuration.nix       # Config principal da VPS
│       ├── disk-config.nix         # Disko
│       ├── hardware-configuration.nix # Gerado automaticamente
│       ├── vars.nix                # Hostname, SSH keys
│       └── config/
│           ├── imp.nix             # Import geral
│           ├── nix-helper.nix      # Ajustes e patches pro nix
│           ├── pkgs.nix
│           └── self-host/
│               ├── firewall.nix    # Config do firewall
│               └── self-host.nix   # Configurações p/ coisas self-host
└── mods/
    ├── home/
    │   ├── home.nix
    │   ├── kitty/
    │   │   ├── kitty.conf
    │   │   ├── kitty.nix
    │   │   └── theme.conf
    │   └── mango/
    │       ├── auto_start.conf
    │       ├── binds.conf
    │       ├── config.conf
    │       ├── mango.nix
    │       ├── noctalia.conf
    │       └── windowrule.conf
    └── nixos/
        ├── fish.nix                # Módulo compartilhado Fish
        ├── nix.nix                 # Módulo compartilhado Nix/nh
        ├── nixos.nix
        └── tailscale/
            └── tailscale.nix
```

---

## 🚀 Comandos Rápidos

```bash
# Rebuild (Alfa) — nh gerencia sudo automaticamente
nh os switch

# Rebuild (darkgui-vps)
nh os switch . -H darkgui-vps

# Atualizar inputs
nix flake update

# Limpar cache (manter últimos 3 gens + 4 dias)
nh clean --keep-since 4d --keep 3

```

---

## 📋 Inputs do Flake

| Input | Uso |
|-------|-----|
| `nixpkgs` (unstable) | Canal principal |
| `chaotic` | Overlay de pacotes |
| `home-manager` | Gestão de usuário |
| `disko` | Particionamento declarativo |
| `flake-parts` | Orquestração do flake |
| `stylix` | Temas e cores |
| `aagl` | Launcher de jogos anime |
| `zen-browser` | Navegador web |
| `millennium` | Customização Steam |
| `proxmox-nixos` | Proxmox (VPS) |
| `nur` | Repositório Nixpkgs da comunidade |
| `treefmt-nix` | Formatação (nixfmt) |
| `noctalia` | Compositor Noctalia |
| `niri` | Compositor Niri |

> Comentados/desativados: `mangowm`, `singularity-desktop`.

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
