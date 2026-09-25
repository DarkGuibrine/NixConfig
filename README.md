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
| **KDE Plasma 6** | ✅ Ativo |
| Umbriel (WM) | ⏸️ Disponível |
| Niri (WM) | ⏸️ Disponível (descomentar `niri` no flake) |
| GNOME | ⏸️ Disponível |
| Cosmic | ⏸️ Disponível |
| Sinty | ⏸️ Disponível (descomentar `singularity-desktop` no flake) |
| Mango (WM) | ⏸️ Disponível (descomentar `mangowm` no flake) |
| dms | ⏸️ Disponível (adicionar inputs `dms`/`quickshell` no flake) |
| Noctalia (Shell) | ⏸️ Disponível (shell do Umbriel) |
| Noctalia Greeter (DM) | ✅ Ativo |

> Seletor unificado de interfaces: altere a opção `desktop` em `modules/alfa/desktop.nix`
> (fonte única de verdade para **system** e **home-manager**; cada DE lê via
> `config.desktop`). Apenas a selecionada é importada (sem dependências extras).
> **Ativo atualmente: `kde`.**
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
- Rede com **NetworkManager** (hostname/usuário/chaves inline em `modules/hosts/omega.nix`)
- Base (Lix, `nh`, fish, sudo-rs, SSH, NetBird, Docker) herdada de `modules/common/` — `config/` tem só os deltas

> ⚠️ Pendências conhecidas: disco sem LUKS (`disk-config.nix` fixa `/dev/sda`).
> SSH (22) e gerência só via NetBird (`wt0`); `docker0` fora do `trustedInterfaces`.

---

## 📦 Estrutura

```
/etc/nixos/
├── flake.lock
├── flake.nix                       # GERADO — não edite (flake-file); `nix run .#write-flake` regenera
└── modules/                        # Padrão dendritic: todo .nix aqui é módulo top-level (flake-parts),
    │                               # auto-importado via import-tree (paths com /_ são ignorados).
    ├── flake-file.nix              # Bootstrap: flakeModules, systems, perSystem + inputs base
    ├── hosts.nix                   # options.hosts + montagem de flake.nixosConfigurations
    ├── common/                     # Base compartilhada (Alfa + omega, via hosts.{Alfa,omega}.nixos)
    │   ├── base.nix                # Locale, pacotes, journald, oomd
    │   ├── nix.nix                 # Lix, nh, nix-ld, allowUnfree
    │   ├── security.nix            # SSH (sem abrir firewall), fail2ban, sudo-rs
    │   ├── services.nix            # NetBird, nftables, Docker base
    │   └── shell.nix               # fish, starship, alias upd
    ├── hosts/
    │   ├── alfa.nix                # hosts.Alfa (bootloader, kernel, usuário, hostname)
    │   └── omega.nix               # hosts.omega (boot, rede, usuário; vars inline)
    ├── system/                     # Um diretório por host
    │   ├── alfa/                   # 🖥️ Tudo do Alfa (hosts.Alfa.nixos / hosts.Alfa.home)
    │   │   ├── _hardware-configuration.nix # Gerado (nixos-generate-config); `_` = fora do auto-import
    │   │   ├── desktop.nix         # options.desktop (seletor de DE, default kde)
    │   │   ├── theme.nix + theme/  # Stylix system+HM + assets (yaml + wallpaper)
    │   │   ├── system.nix / nix.nix / gpu.nix / ollama.nix / patches.nix
    │   │   ├── self-host.nix / virtualization.nix
    │   │   ├── packages.nix / steam.nix / dolphin.nix / workstation.nix
    │   │   ├── desktop/            # Uma DE por arquivo: system + HM juntos, com mkIf no desktop
    │   │   │   └── kde.nix gnome.nix cosmic.nix sinty.nix niri.nix
    │   │   │       mango.nix noctalia.nix umbriel.nix hyprland.nix dms.nix
    │   │   ├── apps/               # zen.nix / nixcord.nix
    │   │   └── home/               # home.nix / packages.nix / kitty.nix + kitty/kitty.conf
    │   └── omega/                  # ☁️ Tudo do omega (hosts.omega.nixos)
    │       ├── _hardware-configuration.nix # Gerado; `_disk-config.nix` é o Disko
    │       └── packages.nix / self-host.nix / firewall.nix
```

---

## 🚀 Comandos Rápidos

```bash
# Validar antes de todo switch (padrão do repo)
nix flake check --no-build

# Após mexer em flake-file.inputs de qualquer módulo, regenerar o flake
nix run .#write-flake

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

> `flake.nix` é **gerado** (`nix run .#write-flake`, via `flake-file`).
> Cada input é declarado com `flake-file.inputs.*` **no módulo que usa**
> (ex.: `millennium` em `modules/system/alfa/steam.nix`).

| Input | Declarado em | Uso |
|-------|--------------|-----|
| `nixpkgs` (unstable) | `modules/hosts.nix` | Canal principal (segue `chaotic`) |
| `chaotic` (nyx) | `modules/hosts.nix` | Overlay de pacotes (mesa-git, kernel CachyOS, Lix…) |
| `home-manager` | `modules/hosts.nix` | Gestão de usuário |
| `disko` | `modules/hosts/omega.nix` | Particionamento declarativo |
| `flake-parts` | `modules/flake-file.nix` | Orquestração do flake |
| `flake-file` | `modules/flake-file.nix` | Geração do `flake.nix` |
| `import-tree` | `modules/flake-file.nix` | Auto-import dos módulos (`modules/`) |
| `stylix` | `modules/system/alfa/theme.nix` | Temas e cores |
| `treefmt-nix` | `modules/flake-file.nix` | Formatação (nixfmt) + devShell |
| `mcp-nixos` | `modules/flake-file.nix` | MCP NixOS (devShell) |
| `aagl` | `modules/system/alfa/packages.nix` | Launcher de jogos anime |
| `zen-browser` | `modules/system/alfa/apps/zen.nix` | Navegador web |
| `millennium` | `modules/system/alfa/steam.nix` | Customização Steam (overlay) |
| `punktfunk` | `modules/system/alfa/self-host.nix` | Remote desktop |
| `ksv-cachyos-settings-nixos` | `modules/system/alfa/patches.nix` | Otimizações CachyOS |
| `nixcord` | `modules/system/alfa/apps/nixcord.nix` | Equibop/Discord |
| `noctalia` (`cachix`) | `modules/system/alfa/desktop/noctalia.nix` | Shell/panel/bar |
| `noctalia-greeter` | `modules/system/alfa/desktop/noctalia.nix` | Display manager (greetd) |
| `umbriel` | `modules/system/alfa/desktop/umbriel.nix` | Compositor ativo |

> ⚠️ `niri`/`mangowm`/`singularity-desktop`/`dms`/`quickshell` **não estão
> declarados** (módulos `desktop/{niri,mango,sinty,dms}.nix` sem `flake-file.inputs`).
> Selecionar a DE correspondente falha com erro orientando onde declarar.

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>