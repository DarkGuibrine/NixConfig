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
| **Alfa** | `x86_64-linux` | Desktop / Workstation / Gaming / IA | CachyOS (genérico, patches BORE) |
| **omega** | `aarch64-linux` | VPS Headless (serviços via Docker + NetBird) | nixpkgs padrão |

> 💡 O kernel do Alfa é o `linuxPackages_cachyos` em `modules/alfa/hardware/boot.nix`. Para a variante LTO basta trocar para `linuxPackages_cachyos-lto`.

---

## 🧩 Módulos compartilhados & Perfis (`common` + `roles`)

Qualquer host declarado em `hosts.<nome>` herda automaticamente `common.nixos` (e `common.home` se tiver `homeUser`), além dos perfis listados em `roles = [ "desktop" "dev" "gaming" "docker" ]`:

| Módulo | O que centraliza |
|--------|------------------|
| `inventory.nix` | Dicionário central de chaves públicas SSH (`workstation`, `server`, `all`), faixa CGNAT do NetBird (`100.64.0.0/10`) e domínio principal (`darkgui.com.br`) |
| `nix.nix` | Lix, `experimental-features`, `accept-flake-config`, `trusted-users=root,@wheel`, paralelismo (`cores=0`, `max-jobs="auto"`), `nh` (clean 8d/7), `nix-ld`, `sops/age/ssh-to-age`, `allowUnfree` |
| `caches.nix` | Substituters core em `common` (`cache.nixos.org`, `nix-community`, `harmonia-alfa`, `harmonia-omega`) e substituters gráficos/Chaotic no role `desktop` |
| `shell.nix` | Atuin (histórico sincronizado via `omega`), Fish (auto-switch seguro em Bash interativo sem quebrar `scp`/`rsync`/`deploy-rs` e devShells), Starship automático em hosts headless, aliases `upd`, `flakeadd`, `deploy-all`, `deploy-omega` e `deploy-alfa` |
| `security.nix` | OpenSSH hardenado (`PermitRootLogin="no"`, só chave, `MaxAuthTries=3`, keepalive), Fail2ban com `ignoreIP` vindo de `inventory.netbirdCidr` + `bantime-increment`, **sudo-rs** (`execWheelOnly`, com senha) |
| `services.nix` | NetBird client e nftables habilitados na base `common` de todas as máquinas |
| `base.nix` | Timezone `America/Bahia` + locale `pt_BR`, kit CLI (`btop`, `fastfetch`, `ripgrep`, `fd`, `jq`, `ncdu`, `dig`, `curl`, `wget`, `htop`, `vim`, `git`, `unzip`, `unrar`, `speedtest`), journald 500M, `cleanOnBoot`, timesyncd, `systemd-oomd` |

> **Como adicionar uma 3ª ou 4ª máquina (ex.: notebook `beta`):**
> Basta criar `modules/beta/default.nix` definindo `hosts.beta = { system = "x86_64-linux"; homeUser = "gui"; roles = [ "desktop" "dev" ]; monitor = { name = "eDP-1"; width = 1920; height = 1080; refresh = 60; mode = "1920x1080@60.000000"; }; ... };` — sem precisar editar nenhum arquivo em `modules/common/` ou duplicar módulos de desktop/apps.

---

## 🎯 Desktop — Alfa

### Interfaces

| Interface | Status |
|-----------|--------|
| **Umbriel (WM)** | ✅ Ativo (DM: Noctalia Greeter) |
| KDE Plasma 6 | ⏸️ Disponível (DM: `plasma-login-manager`) |
| Hyprland (WM) | ⏸️ Disponível (DM: Noctalia Greeter + UWSM) |
| Niri (WM) | ⏸️ Disponível (DM: Noctalia Greeter) |
| Mango (WM) | ⏸️ Disponível (DM: Noctalia Greeter) |
| GNOME | ⏸️ Disponível (DM: GDM) |
| Cosmic | ⏸️ Disponível (DM: `cosmic-greeter`) |
| Noctalia (Shell) | ✅ Shell via `noctalia.service` nos 4 WMs Wayland |

> Seletor unificado de interfaces: altere `desktop` em `modules/roles/desktop/interfaces/default.nix`
> (fonte única de verdade para **system** e **home-manager**; cada DE lê via
> `config.desktop`). Apenas a selecionada é ativada (sem dependências cruzadas no closure).
> **Ativo atualmente: `umbriel`.**

### 🛠️ Otimizações
- **Kernel & Storage**: CachyOS + `zfs_cachyos` (`autoScrub`, `trim`, Sanoid em `zpool/home`, `httm` para restauração interativa, ZED enviando alertas para `ntfy`, **ZFS ARC limitado entre 1 GiB e 12 GiB** liberando ~20 GiB para jogos/VMs/IA) + `/boot` restrito (`0077`)
- **CPU & Memória**: `amd_pstate=active`, `scx_lavd --autopilot` (sem conflito com `ananicy-cpp`), NTSync (`ntsync` + Proton), ZRAM `zstd` 40%, THP `defer+madvise` + shrinker, BBR TCP
- **Áudio**: PipeWire low-latency (`quantum = 512`, `32..1024`), WirePlumber BlueZ codecs, RTKit, limites PAM `@audio`, `snd_hda_intel power_save=0`
- **GPU Intel Arc B570 (Battlemage G21, driver `xe`)**: `chaotic.mesa-git` 64-bit e 32-bit, **LACT** (`services.lact`), VA-API `iHD` zero-copy no MPV, VPL, Intel Compute Runtime, `xe.enable_dsb=0`, telemetria via **Beszel Agent** (`intel_sysfs`)
- **IA Local & Mídia**: `llama.cpp` Vulkan multi-modelo (`presets.ini` sob demanda do HuggingFace, incluindo `Qwen3-8B`, `Qwen2.5-Coder-14B` e `Qwen2.5-Coder-7B`) em `127.0.0.1:8080` (com proxy NetBird na `wt0:11434` para o `Karakeep`), **Open-WebUI** (`127.0.0.1:3080` via OCI integrado ao `SearXNG`), **Immich** (`:2283` / `photos.darkgui.com.br` com ML acelerado na Arc B570), **Syncthing** + **LocalSend** no `roles.desktop`, integrado ao **Zed** + `programs.mcp` (`mcp-nixos`)
- **Gaming & Streaming**: Steam (Proton-GE + Proton-CachyOS), Gamescope, Gamemode, LatencyDevil, MangoHUD, AAGL, Sunshine (VA-API AV1/HEVC) e GPU Screen Recorder

---

## ☁️ VPS — omega

### Serviços
- Disco declarativo via Disko (`/boot` vfat `umask=0077` + `/` ext4 `noatime`) + ZRAM `zstd` 50%
- Podman + OCI declarativo (`dockerCompat` + `podman-auto-update.timer` diário com alerta `OnFailure`) e tuning BBR TCP
- NetBird (overlay `100.104.0.0/16`)
- **Serviços nativos & OCI**: Traefik nativo (80/443 com ACME Let's Encrypt, rate-limit, accessLog para jail `traefik-auth` do Fail2ban, gRPC h2c, proxy HTTPS do `Immich` no Alfa via `wt0` e TCP passthrough), **Gatus** nativo (`:3001` / `status.darkgui.com.br` com alertas `ntfy`), **ntfy-sh** nativo (`:2586` / `ntfy.darkgui.com.br`), **Beszel Hub + Agent** nativo (`:8090` / `metrics.darkgui.com.br`), **Glance** dashboard nativo (`:8091` / `home.darkgui.com.br`), **Miniflux** RSS nativo (`:8092` / `rss.darkgui.com.br`), **Karakeep** bookmarks/read-later com Meilisearch + browser e auto-tag no `llama.cpp` do Alfa (`:3002` / `links.darkgui.com.br`), **Syncthing** P2P (`wt0:8384`), **Atuin** server nativo (`:8889` na `wt0`), Vaultwarden nativo (`:8080`), SearXNG nativo (`:8888` + Valkey/Redis), Forgejo nativo (`:3000` + MariaDB e Runner CI), **Harmonia** binary cache (`:5000` na `wt0`) e containers de apoio (Technitium DNS em `53` e `netbird-server`)
- Backups automatizados para o Proton Drive + Dropbox (Forgejo, Vaultwarden, dump PostgreSQL do `Atuin` e estado do NetBird/Technitium DNS), além de backup deduplicado e criptografado via **Restic** (`restic-backups-proton` às `05:00`) para `proton:backups-restic`, com alerta push via `OnFailure` (`backup-failure-notify@.service` → `ntfy-sh`)
- Firewall nftables: `22/80/443/222` públicos + portas de gerência, DNS, Harmonia (`5000`), Atuin (`8889`), Syncthing (`8384/22000/21027`) e ntfy (`2586`) restritas à interface `wt0`

---

## 📦 Estrutura

```
/etc/nixos/
├── .sops.yaml                          # Regras de criação e chaves age do SOPS
├── flake.lock
├── flake.nix                           # GERADO — não edite; `nix run .#write-flake` regenera
├── secrets/                            # Segredos criptografados (sops-nix)
│   ├── alfa.yaml                       # Segredos do Alfa
│   └── omega.yaml                      # Segredos do omega (tokens, senhas)
└── modules/                            # Padrão dendritic: todo .nix é módulo flake-parts auto-importado
    │                                   # via import-tree (arquivos com prefixo `_` são ignorados).
    ├── flake/                          # ⚙️ Infraestrutura do Flake
    │   ├── inputs.nix                  # flake-file, inputs, systems, treefmt (nixfmt+deadnix), git-hooks e devShell
    │   ├── hosts.nix                   # options.{common,roles,hosts} + nixosConfigurations, HM e deploy-rs
    │   └── topology.nix                # nix-topology (diagramas automáticos de rede/infraestrutura)
    ├── common/                         # 🧩 Base compartilhada automática para todos os hosts
    │   ├── inventory.nix               # Chaves SSH centralizadas, CIDR NetBird e domínio
    │   ├── base.nix                    # Timezone, locale, kit CLI base, journald, oomd
    │   ├── caches.nix                  # Substituters core (`common`) e desktop (`roles.desktop`)
    │   ├── nix.nix                     # Lix, nh, nom, nvd, nix-tree, nix-ld, sops/age, allowUnfree, paralelismo e rede do Nix
    │   ├── security.nix                # OpenSSH hardenado, Fail2ban (ignoreIP NetBird), sudo-rs
    │   ├── services.nix                # NetBird (`common`), nixos-git-sync e firewall nftables base
    │   └── shell.nix                   # Atuin sync, Fish, integração Bash->Fish, Starship e aliases (`upd`, `flakeadd`)
    ├── roles/                          # 🎭 Perfis reutilizáveis (1 pasta por role)
    │   ├── desktop/                    # `roles.desktop` — Interface Gráfica, Temas, Compositores e Apps gerais
    │   │   ├── network.nix             # NetworkManager, NetBird UI, firewall (wt0/Syncthing), LocalSend, Syncthing HM, PT-BR, XKB e ProtonVPN
    │   │   ├── theme/                  # Stylix (system + HM), fontes Nerd/Noto, paletas e wallpaper
    │   │   │   ├── default.nix
    │   │   │   ├── tokyo-night-moon.yaml
    │   │   │   ├── tokyo-night-moon-light.yaml
    │   │   │   └── wallpaper.jpg
    │   │   ├── interfaces/             # Seletor de Interface, Noctalia Shell e Compositores/DEs
    │   │   │   ├── default.nix         # options.desktop + base Wayland (greeter, polkit, keyring, xwayland)
    │   │   │   ├── noctalia.nix        # Noctalia Shell + cliphist / wl-clip-persist (clipboard persistente)
    │   │   │   ├── umbriel.nix         # Compositor Umbriel (ativo)
    │   │   │   ├── niri.nix            # Compositor Niri
    │   │   │   ├── hyprland.nix        # Compositor Hyprland (Lua + UWSM)
    │   │   │   ├── mango.nix           # Compositor Mango
    │   │   │   ├── kde.nix             # KDE Plasma 6 + Karousel
    │   │   │   ├── gnome.nix           # Desktop GNOME
    │   │   │   └── cosmic.nix          # Desktop COSMIC
    │   │   └── apps/                   # Apps gerais do role `desktop` (System + HM)
    │   │       ├── cli.nix + btop/ + starship/ # Base HM, nix-index+comma, Git+Delta, Starship, Btop, Yazi, Zellij, Tea, Fzf, Eza, Zoxide, Bat, Lazygit
    │   │       ├── dolphin.nix         # Dolphin, KIO/GDrive/Fuse, Ark e Partition Manager
    │   │       ├── kitty.nix + kitty/  # Terminal Kitty e atalhos
    │   │       ├── media.nix           # MPV (VA-API zero-copy), VLC, Kdenlive, Loupe, Cava, Torrent
    │   │       ├── social.nix          # Equibop / Nixcord + Telegram, Thunderbird e ProtonMail
    │   │       └── zen.nix             # Zen Browser + CSS Stylix
    │   ├── dev/                        # `roles.dev` — Ferramentas de Desenvolvimento & IA
    │   │   └── default.nix             # direnv+nix-direnv, programs.mcp, Zed (llama.cpp), Antigravity, OpenCode, LM Studio, Godot, LSPs
    │   ├── gaming/                     # `roles.gaming` — Jogos, Launchers e HUD
    │   │   ├── default.nix             # Steam, Gamescope, Gamemode, LatencyDevil, AAGL e Launchers
    │   │   └── mangohud.nix            # MangoHud ordenado com cores Stylix + MangoJuice
    │   └── docker/                     # `roles.docker` — Daemon Docker com autoPrune e rotação de logs
    │       └── default.nix
    ├── alfa/                           # 🖥️ Host Alfa (apenas hardware e serviços exclusivos do Alfa)
    │   ├── default.nix                 # Identidade do host Alfa, roles ativos, monitor, usuário `gui` e chaves SSH
    │   ├── sops.nix                    # sops-nix no Alfa (`secrets/alfa.yaml` + chaves SSH host/gui)
    │   ├── hardware/                   # Kernel, Boot, Storage, GPU, Áudio, Periféricos e Tuning
    │   │   ├── _hardware-configuration.nix
    │   │   ├── boot.nix                # Kernel CachyOS, Lanzaboote (systemd-boot + UKI + Secure Boot)
    │   │   ├── storage.nix             # ZFS (ARC 1–12 GiB, autoScrub, trim, ZED->ntfy), Sanoid, httm e ZRAM 40%
    │   │   ├── gpu.nix                 # Intel Arc B570 (xe, Mesa-git 64/32-bit, LACT, VA-API, VPL, Vulkan)
    │   │   ├── audio.nix               # PipeWire low-latency, Bluetooth, RTKit, PAM @audio, HDA
    │   │   ├── peripherals.nix         # OpenRGB, i2c, fwupd, Wake-on-LAN e udev (Attack Shark/Akko)
    │   │   └── tuning.nix              # AMD P-State, NTSync, Sysctl, THP, I/O udev e scx_lavd
    │   └── services/                   # Serviços específicos do hardware/storage do Alfa
    │       ├── ai.nix                  # llama.cpp server Vulkan (:8080 + proxy NetBird :11434) e Open-WebUI (:3080)
    │       ├── containers.nix          # Docker em ZFS (zpool/docker), Distrobox, Flatpak, AppImage
    │       ├── harmonia.nix            # Harmonia binary cache x86_64 (:5000 na wt0) + harmonia-gc
    │       ├── immich.nix              # Immich (:2283) com aceleração Intel Arc B570 (/dev/dri/renderD128)
    │       ├── monitoring.nix          # Beszel Agent (:45876 na wt0) com GPU intel_sysfs + S.M.A.R.T.
    │       ├── streaming.nix           # Sunshine (VA-API) e GPU Screen Recorder
    │       └── virtualization.nix      # Libvirtd / QEMU-KVM, Virt-Manager, Wine Staging e Winboat
    └── omega/                          # ☁️ VPS ARM64 Headless
        ├── default.nix                 # Identidade do host omega, systemd-boot, ZRAM 50%, nix.optimise, alerta ntfy
        ├── _hardware-configuration.nix # Gerado pelo nixos-generate-config
        ├── _disk-config.nix            # Disko (/boot vfat 0077 + / ext4 noatime)
        ├── firewall.nix                # Portas públicas (22/80/443/222, 3478/udp) + malha NetBird (wt0)
        ├── packages.nix                # Utilitários CLI extras do servidor (just, opencode, rclone, tea, zellij)
        ├── self-host.nix               # Sysctl BBR/forwarding e ZRAM tuning
        ├── sops.nix                    # sops-nix no omega (defaultSopsFile)
        └── services/                   # Serviços do omega (nativos / podman)
            ├── atuin.nix               # Servidor Atuin (:8889 na wt0) + PostgreSQL para sync do shell
            ├── beszel.nix              # Beszel Hub (:8090 / metrics.darkgui.com.br) + agente local
            ├── forgejo.nix             # Forgejo nativo (:3000) + MariaDB (:3306 socket), LFS, dump diário e Runner CI
            ├── gatus.nix               # Gatus nativo (:3001 / status.darkgui.com.br) com alertas ntfy
            ├── glance.nix              # Dashboard Glance (:8091 / home.darkgui.com.br)
            ├── harmonia.nix            # Harmonia binary cache (:5000 na wt0) + harmonia-gc
            ├── karakeep.nix            # Karakeep (:3002 / links.darkgui.com.br) + Meilisearch + llama.cpp (Alfa)
            ├── miniflux.nix            # Miniflux RSS (:8092 / rss.darkgui.com.br) + PostgreSQL local
            ├── netbird.nix             # Bridge Podman `netbird` + Technitium DNS, netbird-server, proxy + backup Proton/Dropbox (com dump Atuin)
            ├── ntfy.nix                # Servidor push ntfy-sh (:2586 / ntfy.darkgui.com.br + wt0)
            ├── podman.nix              # Podman + virtualisation.oci-containers + podman-auto-update.timer
            ├── restic.nix              # Backup Restic deduplicado/criptografado (`restic-backups-proton`) para Proton Drive
            ├── searxng.nix             # SearXNG nativo (:8888) + Valkey/Redis local
            ├── syncthing.nix           # Syncthing P2P (wt0:8384/22000/21027) para sincronização com o Alfa
            ├── traefik.nix             # Traefik nativo (80/443, ACME, accessLog + Fail2ban `traefik-auth`, gRPC, proxy Immich, passthrough)
            └── vaultwarden.nix         # Vaultwarden nativo (:8080) com secrets SOPS + backup automatizado (SQLite + Proton/Dropbox)
```

---

## 🚀 Comandos Rápidos

```bash
# Validar antes de todo switch (padrão do repo)
nix flake check --no-build --all-systems

# Formatar (nixfmt + deadnix) — rode antes de commitar
nix fmt

# Lint sob demanda (deve retornar 0 avisos)
nix develop -c statix check .

# Após mexer em flake-file.inputs (modules/flake/inputs.nix), regenerar o flake:
nix run .#write-flake
# Atalho fish (faz o acima + atualiza o lock):
flakeadd

# Rebuild local (Alfa) — nh gerencia sudo automaticamente
nh os switch
# Atalho fish:
upd

# Deploy multi-máquina com deploy-rs (inclui magicRollback automático):
deploy /etc/nixos          # Atualiza todas as máquinas (Alfa + omega + futuros hosts)
deploy /etc/nixos#omega    # Atualiza apenas a VPS omega (atalho: deploy-omega)
deploy /etc/nixos#Alfa     # Atualiza apenas o Alfa (atalho: deploy-alfa)

# Atualizar inputs
nix flake update

# Limpar gerações antigas (manter últimos 7 gens + 8 dias — padrão do nh)
nh clean --keep-since 8d --keep 7

# Diagnóstico rápido do kernel, CPU e schedulers (Alfa)
kerver
topmem

# Validar configs declarativos de sessão Wayland
noctalia config validate ~/.config/noctalia/config.toml
umbriel config validate -c ~/.config/umbriel/config.toml
```

### Regras que valem lembrar

- **Um dono por domínio (System + HM juntos):** cada arquivo em `modules/roles/{desktop,apps}/` e `modules/alfa/{hardware,services}/` declara lado a lado `nixos` e `home` daquela feature — sem espalhar pacotes da mesma área em múltiplos arquivos.
- **CPU:** `scx_lavd --autopilot` cuida do agendamento interativo, enquanto o `gamemode` eleva o governor para `performance` durante o jogo (`ananicy-cpp` fica desligado para não conflitar com `scx_lavd`).
- **Noctalia Shell:** sobe automaticamente via `programs.noctalia.systemd.enable = true` (`noctalia.service`), sem precisar de `autostart` duplicado nos compositores.
- **Acesso remoto:** no `omega`, gerência interna fica restrita à interface `wt0` (NetBird), protegida no `ignoreIP` do Fail2ban.

---

## 📋 Inputs do Flake

> `flake.nix` é **gerado** (`nix run .#write-flake`, via `flake-file`).
> Os inputs são declarados em `modules/flake/inputs.nix`.

| Input | Consumido em | Uso |
|-------|--------------|-----|
| `nixpkgs` (unstable) | `modules/flake/hosts.nix` | Canal principal (segue `chaotic`) |
| `chaotic` (nyx) | `modules/{alfa,omega}/default.nix` | Kernel CachyOS, ZFS CachyOS, Mesa-git, Proton-CachyOS |
| `home-manager` | `modules/flake/hosts.nix` | Gestão declarativa do usuário (`gui`) |
| `nix-index-database` | `modules/roles/desktop/apps/cli.nix` | Índice pré-gerado do nixpkgs + `comma` (`,`) |
| `disko` | `modules/omega/default.nix` | Particionamento declarativo do `omega` |
| `deploy-rs` | `modules/flake/hosts.nix` | Deploy remoto multi-host com `magicRollback` |
| `sops-nix` | `modules/flake/hosts.nix` | Segredos criptografados com `age` |
| `lanzaboote` | `modules/alfa/hardware/boot.nix` | Secure Boot com `systemd-boot` + UKI |
| `git-hooks` | `modules/flake/inputs.nix` | Pre-commit hooks (`treefmt` + `statix`) |
| `nix-topology` | `modules/flake/topology.nix` | Diagramas automáticos da infraestrutura |
| `flake-parts` | `modules/flake/inputs.nix` | Orquestração modular do flake |
| `flake-file` | `modules/flake/inputs.nix` | Geração declarativa do `flake.nix` |
| `import-tree` | `modules/flake/inputs.nix` | Auto-import recursivo de `modules/` |
| `treefmt-nix` | `modules/flake/inputs.nix` | Formatação (`nixfmt` + `deadnix`) + devShell |
| `stylix` | `modules/roles/desktop/theme/default.nix` | Temas Base16, fontes, ícones e cursores |
| `noctalia` (`cachix`) | `modules/roles/desktop/interfaces/noctalia.nix` | Shell/bar/dock/lockscreen Wayland |
| `noctalia-greeter` | `modules/roles/desktop/interfaces/default.nix` | Display manager (`greetd`) |
| `umbriel` (`cachix`) | `modules/roles/desktop/interfaces/umbriel.nix` | Compositor Wayland Umbriel |
| `niri` | `modules/roles/desktop/interfaces/niri.nix` | Compositor Wayland Niri |
| `mangowm` | `modules/roles/desktop/interfaces/mango.nix` | Compositor Wayland Mango |
| `aagl` | `modules/roles/gaming/default.nix` | Anime Game Launchers |
| `latencydevil` | `modules/roles/gaming/default.nix` | Wrapper de baixa latência para jogos |
| `optiscaler-client` | `modules/roles/gaming/default.nix` | OptiScaler Client |
| `nixcord` | `modules/roles/desktop/apps/social.nix` | Equibop / Discord com plugins declarativos |
| `zen-browser` | `modules/roles/desktop/apps/zen.nix` | Navegador Zen Browser |
| `antigravity-nix` | `modules/roles/dev/default.nix` | Google Antigravity App, IDE e CLI (`agy`) |

---

<div align="center">

**Feito com 💜 e ❄️ NixOS**

</div>
