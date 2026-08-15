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
| KDE Plasma 6 | ⏸️ Disponível |
| GNOME | ⏸️ Disponível |
| Cosmic | ⏸️ Disponível |
| Sinty | ⏸️ Disponível |
| Mango (WM) | ⏸️ Disponível |
| Noctalia (WM) | ⏸️ Disponível |
| DMs | ⏸️ Disponível |

> Seletor unificado de interfaces: altere o valor em `conf/GM/DE/active.nix`
> (fonte única de verdade para **system** e **home-manager**). O mapa de
> módulos fica em `desktops.nix` e as opções em `options.nix`. Apenas a
> selecionada é importada (sem dependências extras).

### 🛠️ Otimizações
- Kernel CachyOS LTO (ZFS)
- BBR TCP, Zram (zstd, 40%), systemd-oomd, `vm.min_free_kbytes`
- PipeWire + WirePlumber (Bluetooth codecs, echo-pop fix)
- GPU Intel Arc (mesa-git via Chaotic, Intel compute/media/VPL)
- Ollama Vulkan + Open WebUI
- LACT, OpenRGB, Ccache
- nix-ld, AppImage, Flatpak
- Steam (Millennium), Gamescope, Gamemode, MangoHUD

---

## ☁️ VPS — darkgui-vps

### Serviços
- Docker com IPv6 (`fd00:db8:1::/64`) e storage ZFS
- Tailscale (exit node) + Netbird
- Self-hosted via Docker (portas 80→8000, 53→5300 via NAT)
- Firewall com regras customizadas (nftables/iptables)
- Rede headless com `systemd-networkd` (DHCP) em vez de NetworkManager
- Nix/Lix e `nh` compartilhados com o Alfa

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
│   │   │       │   ├── gpu.nix         # Driver gráfico (Intel Arc)
│   │   │       │   ├── ollama.nix      # Ollama Vulkan + Open WebUI
│   │   │       │   ├── patchs.nix      # Patches p/ jogos e otimizações
│   │   │       │   ├── self-host.nix   # Docker, Sunshine, Netbird
│   │   │       │   └── stylix.nix      # Tema/cores (Stylix)
│   │   │       ├── DE/                 # Seletor de interfaces
│   │   │       │   ├── active.nix      # Desktop ativo (fonte única)
│   │   │       │   ├── desktops.nix    # Mapa system+home dos desktops
│   │   │       │   ├── options.nix     # Opção nixos-desktop.active
│   │   │       │   ├── impde.nix       # Import da DE/WM selecionada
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
│   │   │           ├── steam.nix       # Steam (Millennium) + Gamescope
│   │   │           └── thunar.nix      # File manager Thunar
│   │   └── HM/                        # Home-Manager (Alfa)
│   │       ├── imp.nix             # Import geral do HM
│   │       ├── configs/
│   │       │   ├── cfhome.nix      # Config do Home-Manager
│   │       │   └── kitty/          # Terminal kitty
│   │       │       ├── kitty.conf
│   │       │       ├── kitty.nix
│   │       │       └── theme.conf
│   │       ├── DE/
│   │       │   ├── cosmic.nix
│   │       │   ├── dms.nix
│   │       │   ├── gnome.nix
│   │       │   ├── impde.nix       # Import da DE ativa (HM)
│   │       │   ├── kde.nix
│   │       │   ├── mango.nix
│   │       │   ├── niri.nix
│   │       │   ├── noctalia.nix
│   │       │   └── sinty.nix
│   │       └── pkgs/
│   │           └── pkgs.nix        # Pacotes do Home-Manager
│   └── darkgui-vps/                # ☁️ VPS
│       ├── flake-module.nix        # Registro do host no flake
│       ├── configuration.nix       # Config principal da VPS
│       ├── disk-config.nix         # Disko
│       ├── hardware-configuration.nix # Gerado automaticamente
│       ├── vars.nix                # Hostname, username, SSH keys
│       └── config/
│           ├── imp.nix             # Import geral
│           ├── nix-helper.nix      # Ajustes e patches pro nix
│           ├── pkgs.nix
│           └── self-host/
│               ├── firewall.nix    # Config do firewall
│               └── self-host.nix   # Docker, Tailscale, SSH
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

# Limpar cache (manter últimos 7 gens + 8 dias — padrão do nh aqui)
nh clean --keep-since 8d --keep 7

```

---

## 📋 Inputs do Flake

| Input | Uso |
|-------|-----|
| `nixpkgs` (unstable) | Canal principal |
| `chaotic` | Overlay de pacotes (mesa-git etc.) |
| `home-manager` | Gestão de usuário |
| `disko` | Particionamento declarativo |
| `flake-parts` | Orquestração do flake |
| `stylix` | Temas e cores |
| `aagl` | Launcher de jogos anime |
| `zen-browser` | Navegador web |
| `millennium` | Customização Steam |
| `treefmt-nix` | Formatação (nixfmt) |
| `noctalia` | Compositor Noctalia |
| `noctalia-greeter` | Display manager do Noctalia |
| `niri` | Compositor Niri |
| `mangowm` | Compositor Mango |

> Comentado/desativado: `singularity-desktop`.

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
