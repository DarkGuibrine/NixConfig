<div align="center">

# ❄️ NixConfig

**Configuração NixOS — Desktop `Alfa` + VPS `omega`**

Desde 22/07/2025

> `nixpkgs` segue `nixpkgs-unstable` (via chaotic/nyx) e o `system.stateVersion`
> está em `25.11` — o badge indica o canal, não a versão do SO.

[![NixOS](https://img.shields.io/badge/NixOS-unstable-blue?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![Flakes](https://img.shields.io/badge/Flakes-enabled-7c3aed?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)]()

</div>

---

## 🖥️ Hosts

| Host | Arquitetura | Função | Kernel |
|------|------------|--------|--------|
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming | CachyOS (genérico) |
| **omega** | `aarch64-linux` | VPS Headless (serviços via Docker + NetBird) | nixpkgs padrão |

> 💡 O kernel do Alfa é o `linuxPackages_cachyos` (genérico, com patches BORE). Para a variante LTO basta trocar para `linuxPackages_cachyos-lto` em `modules/hosts/alfa.nix`.

---

## 🧩 Módulos compartilhados — `modules/common/`

Base importada pelos **2 hosts** (cada host mantém só o delta):

| Módulo | O que centraliza |
|--------|------------------|
| `nix.nix` | Lix, `experimental-features`, `accept-flake-config`, `trusted-users=root,@wheel`, `nh` (clean 8d/7), `nix-ld`, `allowUnfree` |
| `shell.nix` | fish (só em shell interativo, sem quebrar `scp`/`rsync`), starship no omega (no Alfa fica no HM + Stylix), alias `upd` e `flakeadd` |
| `security.nix` | OpenSSH hardenado (`PermitRootLogin="no"`, sem senha, `MaxAuthTries=3`), fail2ban com `ignoreIP` da faixa do NetBird, **sudo-rs** (`execWheelOnly`, com senha) |
| `services.nix` | NetBird (+UI), nftables + firewall ligado, Docker (`enable` + `autoPrune`) |
| `base.nix` | Timezone `America/Bahia` + locale `pt_BR` (defaults), `curl/wget/htop/vim/git`, journald 500M, `cleanOnBoot`, timesyncd, oomd, `EDITOR=vim` |

> Regra: o que é igual nos 2 vai pro `common`; o que difere fica no host com `mkDefault`/`mkForce` explícito.
>
> `nix.gc.automatic` é `false` por padrão no NixOS, e o `nh clean` faz a limpeza.
> O `nix.optimise` só liga no **omega** (`modules/hosts/omega.nix`) porque o store
> dele é ext4; no Alfa o store é CoW (ZFS com `autoScrub` e `trim`) e a varredura diária seria redundante.

---

## 🎯 Desktop — Alfa

### Interfaces

| Interface | Status |
|-----------|--------|
| **Umbriel (WM)** | ✅ Ativo (DM: Noctalia Greeter) |
| KDE Plasma 6 | ⏸️ Disponível (DM: `plasma-login-manager`) |
| Hyprland (WM) | ⏸️ Disponível (DM: Noctalia Greeter) |
| Niri (WM) | ⏸️ Disponível (DM: Noctalia Greeter) |
| Mango (WM) | ⏸️ Disponível (DM: Noctalia Greeter) |
| GNOME | ⏸️ Disponível (DM: GDM) |
| Cosmic | ⏸️ Disponível (DM: cosmic-greeter) |
| Noctalia (Shell) | ✅ Shell dos WMs Wayland acima |

> Seletor unificado de interfaces: altere a opção `desktop` em `modules/system/alfa/desktop.nix`
> (fonte única de verdade para **system** e **home-manager**; cada DE lê via
> `config.desktop`). Apenas a selecionada é importada (sem dependências extras).
> **Ativo atualmente: `umbriel`.**
>
> Todo valor do enum precisa ter um par displayManager + compositor em
> `modules/system/alfa/desktop/<nome>.nix` — sem ele o host fica sem login
> gráfico. Por isso o enum não tem um valor "noctalia" puro: a shell é
> configurada junto dos WMs, não sozinha.
>
> A base comum dos quatro WMs Wayland (greeter, dbus, polkit, keyring, xwayland,
> kdeconnect e variáveis de sessão Wayland) está em `desktop/shell-common.nix`.

### 🛠️ Otimizações
- Kernel CachyOS (compatível com ZFS via `zfs_cachyos`, `autoScrub` + `trim`)
- BBR TCP, Zram (zstd, 40%), `vm.min_free_kbytes` dinâmico
- PipeWire + WirePlumber (Bluetooth codecs, echo-pop fix)
- GPU Intel Arc B570 (Battlemage G21, driver `xe`): Mesa estável, VA-API
  64-bit **e 32-bit** (Wine/Proton), Intel compute/media/VPL
- `llama.cpp` Vulkan multi-modelo (`presets.ini` sob demanda do HuggingFace) em `:8080`
- OpenRGB, Ccache
- nix-ld, AppImage, Flatpak
- Steam, Gamescope, Gamemode, MangoHUD

> **Divisão do CPU:** o `scx_lavd` cuida do scheduler e o `gamemode` mexe no
> governor só durante o jogo.

---

## ☁️ VPS — omega

### Serviços
- Docker com IPv6 (`fd00:db8:1::/64`) — storage padrão (overlay2); o ZFS fica só no Alfa
- NetBird (overlay `100.104.0.0/16`, UI ligada) — Tailscale removido
- **Serviços via Docker**: os `docker-compose.yml` de `/home/nixos/self-host`.
  O compose do netbird traz o Traefik (80/443) e o Technitium (53); a NetBird
  **servidor** é o container `netbirdio/netbird-server`
- Firewall nftables: `22/80/443` públicos + portas de gerência e DNS (`53/444/5300` UDP) restritas à interface `wt0`
- Rede com **NetworkManager** (hostname/usuário/chaves inline em `modules/hosts/omega.nix`)
- Base (Lix, `nh`, fish, sudo-rs, SSH, NetBird, Docker) herdada de `modules/common/` — `omega/` tem só os deltas

> ⚠️ Pendências conhecidas: disco sem LUKS (`_disk-config.nix` fixa `/dev/sda`).
> `22` público é a rede de segurança: o acesso pela malha depende do Traefik do
> compose netbird subir.

---

## 📦 Estrutura

```
/etc/nixos/
├── flake.lock
├── flake.nix                       # GERADO — não edite (flake-file); `nix run .#write-flake` regenera
└── modules/                        # Padrão dendritic: todo .nix aqui é módulo top-level (flake-parts),
    │                               # auto-importado via import-tree (paths com /_ são ignorados).
    ├── flake-file.nix              # Bootstrap: flakeModules, systems, perSystem + inputs
    ├── hosts.nix                   # options.hosts + montagem de flake.nixosConfigurations
    ├── common/                     # Base compartilhada (Alfa + omega, via hosts.{Alfa,omega}.nixos)
    │   ├── base.nix                # Locale, pacotes, journald, oomd
    │   ├── caches.nix              # Substituters e chaves públicas por host (inclui nix-community)
    │   ├── nix.nix                 # Lix, nh, nix-ld, allowUnfree, accept-flake-config
    │   ├── security.nix            # SSH (sem abrir firewall), fail2ban, sudo-rs
    │   ├── services.nix            # NetBird, nftables, Docker base
    │   └── shell.nix               # fish, starship (omega), aliases upd/flakeadd
    ├── hosts/
    │   ├── alfa.nix                # hosts.Alfa (bootloader, kernel, ZFS, usuário, hostname)
    │   └── omega.nix               # hosts.omega (boot, rede, usuário, nix.optimise)
    └── system/                     # Um diretório por host
        ├── alfa/                   # 🖥️ Tudo do Alfa (hosts.Alfa.nixos / hosts.Alfa.home)
        │   ├── _hardware-configuration.nix # Gerado (nixos-generate-config); `_` = fora do auto-import
        │   ├── desktop.nix         # options.desktop (seletor de DE, default umbriel)
        │   ├── audio.nix           # PipeWire low-latency (512 quantum, allowed-rates), BlueZ, RTKit
        │   ├── gpu.nix             # Intel Arc Battlemage B570 (driver xe, Mesa-git, VA-API, compute)
        │   ├── limine.nix          # Bootloader Limine, Secure Boot, Memtest86+
        │   ├── llama-cpp.nix       # llama.cpp server Vulkan multi-modelo
        │   ├── nix.nix             # ccache, appimage, flatpak, hm registry
        │   ├── packages.nix        # Pacotes do sistema, ferramentas de hardware e dev
        │   ├── streaming.nix       # Sunshine game streaming + Docker storage ZFS
        │   ├── system.nix          # NetworkManager, Wake-on-LAN, locale PT-BR, keymap, shell aliases
        │   ├── theme.nix + theme/  # Stylix system+HM + assets (yaml + wallpaper)
        │   ├── tuning.nix          # Sysctl, AMD CPPC P-State, PAM nofile, udev I/O schedulers, SCX, Ananicy, ZRAM 40%
        │   ├── virtualization.nix  # QEMU/KVM, libvirtd, virt-manager
        │   ├── workstation.nix     # Fontes, OpenRGB, fwupd
        │   ├── apps/               # Configurações modulares de aplicativos (Desktop & Home)
        │   │   ├── dolphin.nix     # KDE Dolphin + KIO integration
        │   │   ├── gaming.nix      # Steam, Gamescope, Gamemode, LatencyDevil, AAGL
        │   │   ├── kitty.nix + kitty/ # Terminal Kitty com atalhos e tema
        │   │   ├── mangohud.nix    # MangoHud com métricas ordenadas e cores Stylix
        │   │   ├── nixcord.nix     # Discord / Equibop com plugins e link fixers
        │   │   └── zen.nix         # Zen Browser com perfil e CSS Stylix
        │   ├── desktop/            # Uma DE por arquivo: system + HM juntos, com mkIf no desktop
        │   │   ├── shell-common.nix # Base comum dos WMs Wayland (greeter, dbus, polkit, keyring, xwayland)
        │   │   ├── noctalia.nix    # Noctalia Shell (bar, dock, widgets, plugins)
        │   │   ├── umbriel.nix     # Compositor Umbriel
        │   │   ├── kde.nix         # KDE Plasma 6 + Karousel script
        │   │   ├── niri.nix        # Compositor Niri
        │   │   ├── mango.nix       # Compositor Mango
        │   │   ├── hyprland.nix    # Compositor Hyprland
        │   │   ├── gnome.nix       # Desktop GNOME
        │   │   └── cosmic.nix      # Desktop COSMIC
        │   └── home/               # Home Manager do usuário `gui`
        │       ├── home.nix        # Configuração base: git, delta, fish, btop, cava, lazygit
        │       ├── packages.nix    # Pacotes de usuário (social, dev, multimídia)
        │       ├── btop/           # btop.conf
        │       └── starship/       # starship.toml
        └── omega/                  # ☁️ Tudo do omega (hosts.omega.nixos)
            ├── _hardware-configuration.nix # Gerado; `_disk-config.nix` é o Disko
            ├── firewall.nix        # Regras de firewall e portas NetBird/Traefik
            ├── packages.nix        # Pacotes do servidor VPS
            └── self-host.nix       # Docker IPv6 e sysctl de rede
```

---

## 🚀 Comandos Rápidos

```bash
# Validar antes de todo switch (padrão do repo)
nix flake check --no-build

# Formatar (nixfmt + deadnix) — rode antes de commitar
nix fmt
# Lint sob demanda (fora do treefmt de propósito)
nix develop -c statix check .

# Após mexer em flake-file.inputs de qualquer módulo, regenerar o flake
nix run .#write-flake
# Atalho fish (faz o acima + trava o lock): flakeadd

# Rebuild (Alfa) — nh gerencia sudo automaticamente
nh os switch

# Rebuild (omega) — a partir do Alfa via NetBird/SSH, ou local na VPS
nh os switch . -H omega

# Atualizar inputs
nix flake update

# Limpar cache (manter últimos 7 gens + 8 dias — padrão do nh aqui)
nh clean --keep-since 8d --keep 7

# Conferir que a jail de sshd do fail2ban está ativa
fail2ban-client status sshd

# Validar configs declarativos (rodar após editar os settings)
noctalia config validate ~/.config/noctalia/config.toml
umbriel validate -c ~/.config/umbriel/config.toml
# Nota: config runtime (IPCs/settings GUI) tem precedência e fica em
# ~/.local/state/noctalia/settings.toml — fora do declarativo.
```

### Regras que valem lembrar

- **Um dono por config:** no Alfa o `starship` fica só no Home Manager (integrado ao Stylix), enquanto no omega (sem HM) fica em `common/shell.nix`; `fish` fica nos dois níveis de propósito; Xwayland só via `programs.xwayland.enable`, nunca como pacote solto no PATH.
- **CPU:** `scx_lavd` = scheduler, `gamemode` = governor durante o jogo,
  LACT = monitoramento.
- **Acesso remoto:** no omega, gerência só via NetBird (`wt0`, com portas explícitas no firewall). Por isso o
  `ignoreIP` do fail2ban inclui a faixa do overlay — um ban ali deixa a
  máquina sem nenhum caminho de volta. A jail de sshd vem por padrão do
  módulo quando o openssh está ligado; o `bantime` (10m) e o `maxretry` (3)
  também já são os defaults.

---

## 📋 Inputs do Flake

> `flake.nix` é **gerado** (`nix run .#write-flake`, via `flake-file`).
> Os inputs são declarados em `modules/flake-file.nix`.

| Input | Consumido em | Uso |
|-------|--------------|-----|
| `nixpkgs` (unstable) | `modules/hosts.nix` | Canal principal (segue `chaotic`) |
| `chaotic` (nyx) | `modules/hosts/{alfa,omega}.nix` | Overlay de pacotes (kernel CachyOS, ZFS, Lix…) |
| `home-manager` | `modules/hosts.nix` | Gestão de usuário |
| `disko` | `modules/hosts/omega.nix` | Particionamento declarativo |
| `flake-parts` | `modules/flake-file.nix` | Orquestração do flake |
| `flake-file` | `modules/flake-file.nix` | Geração do `flake.nix` |
| `import-tree` | `modules/flake-file.nix` | Auto-import dos módulos (`modules/`) |
| `stylix` | `modules/system/alfa/theme.nix` | Temas e cores |
| `treefmt-nix` | `modules/flake-file.nix` | Formatação (`nixfmt` + `deadnix`) + devShell |
| `aagl` | `modules/system/alfa/apps/gaming.nix` | Launcher de jogos anime |
| `optiscaler-client` | `modules/system/alfa/home/packages.nix` | OptiScaler Client |
| `zen-browser` | `modules/system/alfa/apps/zen.nix` | Navegador web |
| `punktfunk` | `modules/system/alfa/streaming.nix` | Remote desktop |
| `latencydevil` | `modules/system/alfa/apps/gaming.nix` | Wrapper de baixa latência para jogos (GPU-aware) |
| `nixcord` | `modules/system/alfa/apps/nixcord.nix` | Equibop/Discord |
| `noctalia` (`cachix`) | `modules/system/alfa/desktop/noctalia.nix` | Shell/panel/bar |
| `noctalia-greeter` | `modules/system/alfa/desktop/shell-common.nix` | Display manager (greetd) |
| `umbriel` | `modules/system/alfa/desktop/umbriel.nix` | Compositor Umbriel |
| `niri` | `modules/system/alfa/desktop/niri.nix` | Compositor Niri |
| `mangowm` | `modules/system/alfa/desktop/mango.nix` | Compositor Mango |

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
