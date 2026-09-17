<div align="center">

# ❄️ NixConfig

**Configuração NixOS — Desktop `Alfa` + VPS `omega`**

Desde 22/07/2025

[![NixOS](https://img.shields.io/badge/NixOS-26.11-blue?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![Flakes](https://img.shields.io/badge/Flakes-enabled-7c3aed?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)]()

</div>

---

## 🖥️ Hosts

| Host | Arquitetura | Função | Kernel |
|------|------------|--------|--------|
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming | CachyOS (genérico) |
| **omega** | `aarch64-linux` | VPS Headless (serviços via Docker + NetBird) | padrão |

> 💡 O kernel do Alfa é o `linuxPackages_cachyos` (genérico, com patches BORE). Para a variante LTO basta trocar para `linuxPackages_cachyos-lto` em `hosts/Alfa/configuration.nix`.

---

## 🧩 Módulos compartilhados — `modules/common/`

Base importada pelos **2 hosts** (cada host mantém só o delta):

| Módulo | O que centraliza |
|--------|------------------|
| `nix.nix` | Lix, `experimental-features`, `trusted-users=root,@wheel`, `optimise.automatic`, `nh` (clean 8d/7), `nix-ld`, `allowUnfree` (`gc.automatic=false` — o `nh clean` já faz o trabalho) |
| `shell.nix` | fish (só em shell interativo, sem quebrar `scp`/`rsync`), starship, alias `upd` |
| `security.nix` | OpenSSH hardenado (`PermitRootLogin="no"`, sem senha, `MaxAuthTries=3`), fail2ban, **sudo-rs** (`execWheelOnly`, com senha) |
| `services.nix` | NetBird (+UI), nftables + firewall ligado, Docker (`enable` + `autoPrune`) |
| `base.nix` | Timezone `America/Bahia` + locale `pt_BR` (defaults), `curl/wget/htop/vim/git`, journald 500M, `cleanOnBoot`, timesyncd, oomd, `EDITOR=vim` |

> Regra: o que é igual nos 2 vai pro `common`; o que difere fica no host com `mkDefault`/`mkForce` explícito.

---

## 🎯 Desktop — Alfa

### Interfaces

| Interface | Status |
|-----------|--------|
| **Umbriel (WM)** | ✅ Ativo |
| Niri (WM) | ⏸️ Disponível (descomentar `niri` no flake) |
| KDE Plasma 6 | ⏸️ Disponível |
| GNOME | ⏸️ Disponível |
| Cosmic | ⏸️ Disponível |
| Sinty | ⏸️ Disponível (descomentar `singularity-desktop` no flake) |
| Mango (WM) | ⏸️ Disponível (descomentar `mangowm` no flake) |
| dms | ⏸️ Disponível (adicionar inputs `dms`/`quickshell` no flake) |
| Noctalia (Shell) | ✅ Ativo (shell do Umbriel) |
| Noctalia Greeter (DM) | ✅ Ativo |

> Seletor unificado de interfaces: altere o valor em `conf/GM/DE/active.nix`
> (fonte única de verdade para **system** e **home-manager**). O mapa de
> módulos fica em `desktops.nix` e as opções em `options.nix`. Apenas a
> selecionada é importada (sem dependências extras). **Ativo atualmente: `umbriel`.**
>
> ⚠️ `niri`/`mangowm`/`singularity-desktop` ficam **comentados no `flake.nix`**
> quando não estão em uso (descomente o input correspondente antes de selecionar
> a DE). `dms` exige adicionar os inputs `dms`/`quickshell`.

### 🛠️ Otimizações
- Kernel CachyOS (compatível com ZFS via `zfs_cachyos`)
- BBR TCP, Zram (zstd, 40%), `vm.min_free_kbytes` dinâmico
- PipeWire + WirePlumber (Bluetooth codecs, echo-pop fix)
- GPU Intel Arc (mesa-git via Chaotic, Intel compute/media/VPL)
- Ollama Vulkan + Open WebUI
- LACT, OpenRGB, Ccache
- nix-ld, AppImage, Flatpak
- Steam (Millennium), Gamescope, Gamemode, MangoHUD

---

## ☁️ VPS — omega

### Serviços
- Docker com IPv6 (`fd00:db8:1::/64`) — storage padrão (overlay2); o ZFS fica só no Alfa
- NetBird (overlay `100.104.0.0/16`, UI ligada) — Tailscale removido
- Traefik via Docker escuta 80/443 direto (sem NAT 80→8000); dashboard só via NetBird (`wt0`)
- Firewall nftables: `22/80/443` públicos + gerência (`22,3000,8000,8443,9000`, `53/5300` UDP) só em `wt0`
- Rede com **NetworkManager** (as variáveis ficam em `vars.nix`)
- Base (Lix, `nh`, fish, sudo-rs, SSH, NetBird, Docker) herdada de `modules/common/` — `config/` tem só os deltas

> ⚠️ Pendências conhecidas: `22` ainda público em `allowedTCPPorts` (mover só p/ `wt0`), `docker0` em `trustedInterfaces` (bypassa o firewall), disco sem LUKS (`disk-config.nix` fixa `/dev/sda`).

---

## 📦 Estrutura

```
/etc/nixos/
├── flake.lock
├── flake.nix                       # Entrada principal do flake
├── flakeModules/
│   └── nixos.nix                   # Helper p/ criar hosts (mkNixosHost)
├── modules/
│   └── common/                     # 🧩 Base compartilhada (Alfa + omega)
│       ├── default.nix             # Importa tudo abaixo
│       ├── nix.nix                 # Lix, nh, nix-ld, allowUnfree
│       ├── shell.nix               # fish, starship, alias upd
│       ├── security.nix            # SSH, fail2ban, sudo-rs
│       ├── services.nix            # NetBird, nftables, Docker base
│       └── base.nix                # Locale, pacotes, journald, oomd
├── hosts/
│   ├── Alfa/                       # 🖥️ Desktop
│   │   ├── flake-module.nix        # Registro do host no flake
│   │   ├── configuration.nix       # Config principal do PC
│   │   ├── hardware-configuration.nix # Gerado automaticamente
│   │   ├── home.nix                # Config principal do Home-Manager
│   │   ├── conf/
│   │   │   ├── GM/
│   │   │   │   ├── imp.nix             # Import geral do GM
│   │   │   │   ├── configs/
│   │   │   │   │   ├── cfsystem.nix    # Configurações gerais do sistema
│   │   │   │   │   ├── imp.nix         # Import das coisas do configs
│   │   │   │   │   ├── nixhelper.nix   # Ajustes e patches pro nix
│   │   │   │   │   ├── gpu.nix         # Driver gráfico (Intel Arc)
│   │   │   │   │   ├── ollama.nix      # Ollama Vulkan + Open WebUI
│   │   │   │   │   ├── patchs.nix      # Patches p/ jogos e otimizações
│   │   │   │   │   ├── self-host.nix   # Docker, Sunshine, Netbird
│   │   │   │   │   └── stylix.nix      # Tema/cores (Stylix)
│   │   │   │   ├── DE/                 # Seletor de interfaces
│   │   │   │   │   ├── active.nix      # Desktop ativo (fonte única)
│   │   │   │   │   ├── desktops.nix    # Mapa system+home dos desktops
│   │   │   │   │   ├── options.nix     # Opção nixos-desktop.active
│   │   │   │   │   ├── impde.nix       # Import da DE/WM selecionada
│   │   │   │   │   ├── cosmic.nix
│   │   │   │   │   ├── dms.nix
│   │   │   │   │   ├── gnome.nix
│   │   │   │   │   ├── kde.nix
│   │   │   │   │   ├── mango.nix
│   │   │   │   │   ├── niri.nix
│   │   │   │   │   ├── noctalia.nix
│   │   │   │   │   ├── sinty.nix
│   │   │   │   │   └── umbriel.nix
│   │   │   │   └── Pkgs/
│   │   │   │       ├── imp_pkgs.nix    # Import dos pkgs
│   │   │   │       ├── pkgsconfig.nix  # Config de alguns pacotes
│   │   │   │       ├── pkgs.nix        # Pacotes instalados no sistema
│   │   │   │       ├── steam.nix       # Steam (Millennium) + Gamescope
│   │   │   │       ├── thunar.nix      # File manager Thunar (desativado)
│   │   │   │       └── dolphin.nix     # File manager Dolphin
│   │   │   ├── HM/                        # Home-Manager (Alfa)
│   │   │   │   ├── imp.nix             # Import geral do HM
│   │   │   │   ├── configs/
│   │   │   │   │   ├── cfhome.nix      # Config do Home-Manager
│   │   │   │   │   ├── stylix.nix      # Tema/cores (Stylix)
│   │   │   │   │   └── kitty/          # Terminal kitty
│   │   │   │   │       ├── kitty.conf
│   │   │   │   │       ├── kitty.nix
│   │   │   │   │       └── theme.conf
│   │   │   │   ├── DE/
│   │   │   │   │   ├── cosmic.nix
│   │   │   │   │   ├── dms.nix
│   │   │   │   │   ├── gnome.nix
│   │   │   │   │   ├── impde.nix       # Import da DE ativa (HM)
│   │   │   │   │   ├── kde.nix
│   │   │   │   │   ├── mango.nix
│   │   │   │   │   ├── niri.nix
│   │   │   │   │   ├── noctalia.nix
│   │   │   │   │   ├── sinty.nix
│   │   │   │   │   └── umbriel.nix
│   │   │   │   └── pkgs/
│   │   │   │       └── pkgs.nix        # Pacotes do Home-Manager
│   │   │   └── stylix/                 # Temas Stylix
│   │   │       ├── monochrome.yaml
│   │   │       ├── tokyo-night.yaml
│   │   │       ├── tokyo-night-moon.yaml
│   │   │       └── tokyo-night-moon-light.yaml
│   └── omega/                      # ☁️ VPS
│       ├── flake-module.nix        # Registro do host no flake
│       ├── configuration.nix       # Config principal da VPS
│       ├── disk-config.nix         # Disko
│       ├── hardware-configuration.nix # Gerado automaticamente
│       ├── vars.nix                # Hostname, username, SSH keys
│       └── config/
│           ├── imp.nix             # Import geral (+ modules/common)
│           ├── nix-helper.nix      # Deltas do omega (base está no common)
│           ├── pkgs.nix
│           └── self-host/
│               ├── firewall.nix    # Portas públicas + regras wt0
│               └── self-host.nix   # Deltas Docker (IPv6), sysctl forward
```

---

## 🚀 Comandos Rápidos

```bash
# Validar antes de todo switch (padrão do repo)
nix flake check --no-build

# Rebuild (Alfa) — nh gerencia sudo automaticamente
nh os switch

# Rebuild (omega) — a partir do Alfa via NetBird/SSH, ou local na VPS
nh os switch . -H omega

# Atualizar inputs
nix flake update

# Limpar cache (manter últimos 7 gens + 8 dias — padrão do nh aqui)
nh clean --keep-since 8d --keep 7

# Validar configs declarativos (rodar após editar os settings)
noctalia config validate ~/.config/noctalia/config.toml
umbriel validate -c ~/.config/umbriel/config.toml
# Nota: config runtime (IPCs/settings GUI) tem precedência e fica em
# ~/.local/state/noctalia/settings.toml — fora do declarativo.
```

---

## 📋 Inputs do Flake

| Input | Uso |
|-------|-----|
| `nixpkgs` (unstable) | Canal principal |
| `chaotic` (nyx) | Overlay de pacotes (mesa-git, kernel CachyOS, Lix…) |
| `home-manager` | Gestão de usuário |
| `disko` | Particionamento declarativo |
| `flake-parts` | Orquestração do flake |
| `stylix` | Temas e cores |
| `treefmt-nix` | Formatação (nixfmt) + devShell |
| `aagl` | Launcher de jogos anime |
| `zen-browser` | Navegador web |
| `millennium` | Customização Steam (overlay) |
| `noctalia` (`cachix`) | Shell/panel/bar (roda como shell do Umbriel) |
| `noctalia-greeter` | Display manager (greetd) |
| `umbriel` | Compositor ativo |
| `niri` | Compositor Niri — ⚠️ **comentado** |
| `mangowm` | Compositor Mango — ⚠️ **comentado** |
| `singularity-desktop` | Sinty — ⚠️ **comentado** |

> ⚠️ `dms` e `quickshell` são referenciados em `DE/dms.nix` mas **não estão
> declarados** no `flake.nix` — selecionar `dms` quebra o build até que sejam adicionados.

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>