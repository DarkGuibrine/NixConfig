<div align="center">

# ❄️ NixConfig

**Infraestrutura Declarativa Multi-Host em NixOS — Workstation `Alfa` & VPS `omega`**

[![NixOS Unstable](https://img.shields.io/badge/NixOS-unstable-5277C3?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org)
[![Lix](https://img.shields.io/badge/Engine-Lix-7c3aed?style=for-the-badge&logo=nixos&logoColor=white)](https://lix.systems)
[![Flake Parts](https://img.shields.io/badge/Architecture-Flake--Parts%20%2B%20Import--Tree-0f766e?style=for-the-badge)]()
[![SOPS + age](https://img.shields.io/badge/Secrets-sops--nix%20%2B%20age-f59e0b?style=for-the-badge)]()

</div>

---

## ⚡ Visão Geral da Infraestrutura

Configuração 100% declarativa que unifica uma workstation de uso diário, desenvolvimento, jogos e IA local (**`Alfa`**) e uma VPS ARM64 de serviços self-hosted (**`omega`**), interconectadas por uma malha privada WireGuard (**NetBird `wt0`**, `100.64.0.0/10`) com DNS Split-Horizon (**Technitium DNS**) e deploys atômicos com auto-rollback (**`deploy-rs`**).

| Host | Plataforma | Papel Principal | Usuário | IP NetBird (`wt0`) | Boot & Filesystem | Roles Ativas |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`Alfa`** | `x86_64-linux` | Workstation, Dev, Gaming & IA Vulkan | `gui` | `100.104.157.198` | `systemd-boot` + `sbctl` (Secure Boot) + OpenZFS + ZRAM | `desktop`, `dev`, `gaming`, `docker`, `performance` |
| **`omega`** | `aarch64-linux` | VPS Headless, Edge Proxy, VPN & DNS | `nixos` *(sem HM)* | `100.104.151.223` | `systemd-boot` + Disko (`zroot`, OpenZFS) + ZRAM | `server` (srvos), `cloud-backup` |

> [!TIP]
> O **`Alfa`** habilita `boot.binfmt.emulatedSystems = [ "aarch64-linux" ]`, permitindo avaliar e construir derivações ARM64 do **`omega`** diretamente na workstation.

### Stack Técnica Principal
- **Núcleo Nix:** **Lix** (`lixPackageSets.git`, branch main), `flake-parts`, `import-tree`, `tack` (`pins.toml`/`pins.lock.json`), `nh`, `angrr` (poda automática de `.direnv/` e `result*`), `nix-eval-jobs`, `nix-fast-build`, `iets`, `dix`, `nix-output-monitor`, `nvd` e `nix-topology`.
- **Kernel & Hardware (`Alfa`):** `linuxPackages_cachyos`, Ryzen 5 5500 (`amd_pstate=active`, `scx_lavd` BPF scheduler, `ntsync`), GPU **Intel Arc B570** (`xe` com Early KMS no `initrd`, `chaotic.mesa-git`, LACT, VA-API `iHD`) e `zfs_cachyos` (ARC 1–12 GiB, autoScrub + TRIM, tuning declarativo via `disko-zfs`, **sem snapshots automáticos**); hardware detectado pelo `nixos-facter` (`hosts/alfa/hardware/facter.json`).
- **Desktop Wayland (`Alfa`):** Seletor único ativo em **Umbriel** (com perfis prontos para Hyprland/UWSM, Niri, Mango, KDE Plasma 6, GNOME e COSMIC), **Noctalia Shell** + `noctalia-greeter`, **Luciole** (file manager e portal `FileChooser` Wayland nativo da família Noctalia + GVfs), **Stylix** (*Tokyo Night Moon*) e **PipeWire** de baixa latência.
  - Noctalia v5.6: `[plugins]` com a fonte `official` **pinada pelo flake** (`inputs.noctalia-plugins`, `type = "fetch"`), tema Stylix↔Noctalia nos dois modos (paleta custom `.dark`/`.light`), `greeter_sync` automático e ordenação por `umbriel-session.target`.
  - Luciole é o handler `inode/directory` (`xdg.mimeApps`), com `checkConfig` validado em build; `xdg-terminal-exec` aponta para o kitty.
- **Ferramentas de sistema (`Alfa`):** **LinuxToys** (`inputs.linuxtoys` + `programs.linuxtoys.enable`) — catálogo declarativo de apps/tweaks/scripts no desktop (sem self-update fora do Nix); **temporariamente desativado** na Alfa até o nixpkgs/linuxtoys corrigir a incompatibilidade `python312`/`sphinx` (ver `ai/brain/03-BUGS-E-WORKAROUNDS.md`).
- **Segurança, Containers & Backups (`omega`):** `sudo-rs` (`execWheelOnly`), OpenSSH só por chave, `nftables` + Fail2ban + **CrowdSec** (IPS colaborativo com bouncer `nftables`), containers Podman declarativos via **`quadlet-nix`** (imagens `:latest` atualizadas às 04:00 pelo `podman-auto-update`), segredos `sops-nix` + `age`, snapshots **Restic** (check semanal com `--read-data-subset`, espelho local e segunda cópia no Alfa, UI **Backrest** `wt0-only` com login) e `.tar.gz.age` no **Proton Drive** e **Dropbox** (inclui chaves de host e `rclone.conf`), com métricas de frescor no Grafana, watchdog externo no Alfa e alertas via **ntfy**.

---

## 🏗️ Arquitetura Modular do Repositório

```mermaid
flowchart LR
  subgraph Flake["modules/flake/"]
    Inputs["pins.toml\n(tack)"]
    Inventory["inventory.nix\n(IPs, chaves, domínio)"]
    Orch["hosts.nix\n(Orquestrador)"]
  end

  subgraph Layers["Camadas Desacopladas"]
    Reg["flake.modules.nixos / .homeManager\n(features nomeadas)"]
    Manifest["hosts/<host>/default.nix\n(modules + homeModules)"]
    Pkgs["pkgs/ + modules/flake/packages.nix\n(Pacotes customizados + overlay)"]
    Hosts["hosts/{alfa,omega}/\n(Hardware & Serviços)"]
  end

  Inputs --> Orch
  Inventory --> Orch
  Pkgs --> Orch
  Reg --> Orch
  Hosts --> Orch

  Orch --> Alfa["nixosConfigurations.Alfa\n(aplicado com nh)"]
  Orch --> Omega["nixosConfigurations.omega\n+ deploy.nodes.omega"]
```

### Árvore de Diretórios

```text
/etc/nixos/
├── flake.nix                       # Wrapper estável que avalia `import ./.tack`
├── justfile                        # Receitas do dia a dia (check, switch, omega, diff)
├── .tack/                          # Pins (pins.toml + pins.lock.json) e resolver gerado
├── .sops.yaml                      # Regras de criptografia age por host/escopo
├── AGENTS.md                       # Ponteiro (o guia completo vive em `ai/`)
├── ai/                             # Tudo que é contexto para agentes
│   ├── AGENTS.md                   # Guia completo de arquitetura, riscos e checklist
│   ├── AGENT.md                    # Entrada curta para harnesses que buscam esse nome
│   └── brain/                      # Memória técnica: topologia, ADRs, bugs, roadmap
├── .graphifyrc                     # Configuração do Graphify
├── .forgejo/                       # CI/CD: Secrets Guard, lint, flake check & dry-build
├── secrets/                        # Segredos criptografados (alfa.yaml, omega.yaml)
├── pkgs/                           # Derivações (callPackage), descobertas por modules/flake/packages.nix
├── hosts/                          # Configurações específicas por máquina
│   ├── alfa/                       # Workstation (boot/chaotic, ZFS, periféricos, amd_pstate, VMs, sops; Immich desativado)
│   └── omega/                      # VPS ARM64 (Disko, firewall, Traefik, NetBird, DNS, Forgejo, Vaultwarden, Restic, Backrest, `_catalog.nix`)
└── modules/
    ├── flake/                      # Wiring flake-parts (registry, hosts, inventory, topology, tooling)
    ├── system/                     # Camada de SO: base, nix, caches, security, network, git-sync, shell, linuxtoys, docker, home-base, dev-tools
    ├── hardware/                   # Drivers/tuning reutilizáveis (intel-arc, audio-lowlatency)
    ├── services/                   # Serviços reutilizáveis (alerts, monitoring)
    ├── desktop/                    # Desktop: apps/tema/shell + sessions/ (Umbriel ativo; Hyprland, Niri, Mango, KDE, GNOME, COSMIC alternativos)
    ├── dev/                        # Toolchain, LSPs, `direnv` e stack de IA unificada em `dev/ai/`
    └── gaming/                     # Steam, gamemode, gamescope, MangoHud e host Punktfunk
```

> [!IMPORTANT]
> Cada arquivo segue o padrão **dendritic**: declara `flake.modules.nixos.<feature>`
> e/ou `flake.modules.homeManager.<feature>` (opção oficial do flake-parts) em vez
> de importar outros módulos; várias definições do mesmo nome se mesclam. Não há
> `specialArgs`: `inputs`/`inventory` vêm por closure e a identidade do host pela
> opção tipada `config.host.{name,user,desktop,monitor}` (`osConfig.host` no HM). As duas metades de uma feature ficam no
> **mesmo arquivo**; pastas com `default.nix` só aparecem quando o arquivo
> cresce e precisa de splits (`umbriel/keybinds.nix`, `noctalia/palette.nix`). Arquivos com prefixo `_` são ignorados pelo
> `import-tree` e ficam reservados a artefatos que não são módulos
> (ex.: `hosts/omega/services/_catalog.nix`, que é só dados).

---

## 🌐 Catálogo Resumido de Serviços

### HTTPS via Traefik no `omega` (`*.darkgui.com.br`)

| Serviço | Endereço | Acesso | Backend | Finalidade |
| :--- | :--- | :--- | :--- | :--- |
| **Site pessoal** | `https://darkgui.com.br` (alias `www.*`) | Público (`/admin` com senha do `sops`) | Quadlet `127.0.0.1:8095` | Portfólio, blog e currículo bilíngue (imagem Nix do repo `DarkGui/darkgui-site`) |
| **Glance** | `https://home.darkgui.com.br` | Público | `omega:8091` | Portal central e monitoramento rápido |
| **Gatus** | `https://status.darkgui.com.br` | Público | `omega:3001` | Status page e healthchecks integrados ao `ntfy` |
| **Vaultwarden** | `https://vault.darkgui.com.br` | Público (`/admin` 🔒 `wt0`) | `omega:8080` | Cofre de senhas Bitwarden + espelhamento cifrado |
| **Forgejo** | `https://git.darkgui.com.br` | Público (SSH `:222`) | `omega:3000` | Git self-hosted, LFS, Forgejo Actions Runner e push mirror para o GitHub (`DarkGuibrine/NixConfig`) |
| **Miniflux** | `https://rss.darkgui.com.br` | Público | `omega:8092` | Leitor RSS minimalista sobre PostgreSQL |
| **Karakeep** | `https://links.darkgui.com.br` | Público | `omega:3002` | Bookmarks/read-later com auto-tag via `llama.cpp` do `Alfa` |
| **NetBird** | `https://netbird.darkgui.com.br` | Público | Quadlet `172.30.0.2/3/5` | Coordenação, relay, proxy TLS e painel da VPN Mesh |
| **OxiCloud** | `https://cloud.darkgui.com.br` (aliases DAV `webdav.*` e `dav.*`) | Público (owner criado; WebDAV/DAV por app password) | `omega:8086` (metrics `:9186`) | Nuvem pessoal (arquivos, WebDAV, Nextcloud DAV `/remote.php/dav/`, CalDAV/CardDAV, links e lixeira); substitui o WebDAV |
| **Technitium DNS** | `https://dns.darkgui.com.br` | 🔒 `wt0-only` | Quadlet `172.30.0.53` / `fd00:172:30::53` | Adblock (HaGeZi PRO++), Quad9 DoH (`dns10.quad9.net`), DoH (`/dns-query`) e Split-Horizon |
| **SearXNG** | `https://searxng.darkgui.com.br` | 🔒 `wt0-only` | `omega:8888` | Metabuscador privado (+ RAG web search do Open-WebUI) |
| **Beszel** | `https://metrics.darkgui.com.br` | 🔒 `wt0-only` | `omega:8090` | Métricas históricas de CPU, GPU, S.M.A.R.T., ZFS e containers |
| **Grafana** | `https://grafana.darkgui.com.br` | 🔒 `wt0-only` | `omega:3003` | 12 dashboards (curados + modelos Node Exporter Full, Traefik Oficial, VictoriaMetrics/VictoriaLogs, Gatus e ntfy), MetricsQL, logs (VictoriaLogs) e alertas via `ntfy` |
| **ntfy** | `https://ntfy.darkgui.com.br` | 🔒 `wt0-only` | `omega:2586` | Alertas push da infraestrutura (`infra-alerts`) |
| **Backrest** | `https://backups.darkgui.com.br` | 🔒 `wt0-only` + login | `omega:9898` | Inspeção e restore de snapshots Restic (repo `proton-backups`, restores em `/var/lib/backrest/restores`) |
| **Punktfunk** | `https://punktfunk.darkgui.com.br` | 🔒 `wt0-only` | `Alfa:47992` (`wt0`, HTTPS autoassinado) | Console web do host de game streaming (pareamento de aparelhos) |
| **Immich** *(desativado)* | `https://photos.darkgui.com.br` | — | `Alfa:2283` (`wt0`) | Desativado temporariamente em `hosts/alfa/services/immich.nix` |

### Serviços Internos (`wt0`) e Locais (`Alfa`)

| Escopo | Serviço | Endereço | Finalidade |
| :--- | :--- | :--- | :--- |
| 🔒 `wt0` (`omega`) | **Atuin / Syncthing** | `100.104.151.223:8889` / `:8384` | Sync criptografado de histórico do shell e arquivos P2P |
| 🔒 `wt0` / 🏠 LAN (`Alfa`) | **llama.cpp Proxy / Punktfunk** | `100.104.157.198:11434` / console `:47992` (nativo `UDP 9777`) | API LLM para o `omega` e game streaming (host Punktfunk; pareamento obrigatório) |
| 💻 Local (`Alfa`) | **llama.cpp Vulkan & Open-WebUI** | `127.0.0.1:8080` / `127.0.0.1:3080` | Inferência local multi-modelo GGUF sob demanda + interface de chat (container `:latest` atualizado às 04:00) |

---

## 🚀 Operação no Dia a Dia

### 1. Rebuild Local (`Alfa` — Sistema + Home Manager integrado)
Como o Home Manager roda acoplado como módulo NixOS (`useGlobalPkgs = true`), um único switch aplica sistema e perfil do usuário `gui`:
```bash
nh os switch                        # Atalho no Fish: upd
nh os test                          # Testa a configuração sem gravar entrada de boot
just dry                            # nh os build --dry: o que seria construído/baixado
nh clean --keep-since 8d --keep 7   # Limpa gerações antigas e coleta lixo da store
```

### 2. Deploy Remoto (`omega` e Multi-Host com Auto-Rollback)
```bash
deploy /etc/nixos#omega             # Deploy no omega com magicRollback (atalho: updo / deploy-omega)
upda                                # Alias Fish: nh os switch no Alfa + deploy no omega
```

### 3. Gerenciamento de Inputs do Flake (tack)
> [!WARNING]
> Nunca edite `flake.nix` nem `.tack/default.nix` diretamente. Declare pins em `.tack/pins.toml` e atualize o lock com `tack`.

```bash
nix run .#tack -- look                    # Mostra drift dos pins sem alterar o lock
nix run .#tack -- update                  # Atualiza todos os pins (pins.lock.json)
nix run .#tack -- update stylix chaotic   # Atualiza apenas pins específicos
nix run .#tack -- add <nome> <url>        # Adiciona um pin
nix run .#tack -- rm <nome>               # Remove um pin
pinupd                                    # Alias Fish: `tack update` na raiz do repo (token via with-gh-token)
```

### 4. Gerenciamento de Segredos (`sops-nix` + `age`)
```bash
sops secrets/omega.yaml             # Edita/adiciona segredos da VPS omega
sops secrets/alfa.yaml              # Edita/adiciona segredos da workstation Alfa
sops updatekeys secrets/omega.yaml  # Re-criptografa após alterar chaves destinatárias no .sops.yaml
```

### 5. Validação, Lint e Diagnóstico
```bash
nix fmt                                                                      # Formata Nix (nixfmt) e limpa código morto (deadnix)
nix develop -c statix check .                                                # Verifica boas práticas e anti-patterns Nix
nix flake check --no-build --all-systems                                     # Valida avaliação de x86_64 + aarch64 e deployChecks
nix-eval-jobs --workers 4 --flake .#hydraJobs                                # Avaliação multi-core paralela de Alfa, omega e Home Manager
nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --dry-run  # Simula plano de build do Alfa
dix /run/current-system /nix/var/nix/profiles/system                         # Diff detalhado de closures/pacotes entre gerações
angrr status                                                                 # Inspeciona políticas de retenção de GC roots (.direnv/result*)
kerver                                                                       # Inspeciona kernel, CPU, I/O e sched_ext no Alfa
topmem                                                                       # Consumo de RAM, ZRAM e KSM por processo no Alfa
just topology                                                                # Renderiza o diagrama nix-topology em result-topology
just audit                                                                   # Audita CVEs conhecidos no sistema com vulnix
just verify-config                                                           # Valida Noctalia/Umbriel/Luciole com os binários pinados (falha em WARN inesperado)
```

### 6. Memória Técnica e Grafo Estrutural
O repositório mantém duas camadas de contexto para agentes/IA:

- **`ai/brain/`** — cofre Markdown versionado (compatível com Obsidian) com topologia, ADRs, bugs/workarounds e roadmap. Comece por `ai/brain/00-INDEX.md`.
- **Graphify** — grafo estrutural de módulos, opções (`options.*`), hosts, roles, serviços, inputs e segredos (apenas nomes). O Graphify não tem gramática Nix; o extrator próprio `ai/graphify-nix.py` gera `graphify-out/graph.json` e o `graphify cluster-only` adiciona comunidades/relatório.

```bash
nix run .#graphify-nix                              # reindexa módulos/workflows e clusteriza
graphify query "quem usa option:inventory.netbirdIps" --budget 800
graphify path --undirected "host:Alfa" "service:immich"
graphify explain "input:chaotic"
```

`graphify` e `graphify-nix` estão no `devShells.default`. Artefatos (`graphify-out/`) e estado do Obsidian (`.obsidian/workspace*.json`) são ignorados pelo Git.

### 7. Como Adicionar um Novo Host (Ex.: Notebook `beta`)
Crie `hosts/beta/default.nix` declarando:

```nix
{ ... }: {
  hosts.beta = {
    system = "x86_64-linux";
    homeUser = "gui";
    desktop = "umbriel";
    monitor = { name = "eDP-1"; width = 1920; height = 1080; refresh = 60; mode = "1920x1080@60.000000"; };

    # Copie os grupos que esta máquina tem (veja hosts/alfa como referência).
    modules = [
      "base" "nix" "caches" "security" "network" "git-sync" "shell"
      "desktop-greeter" "desktop-caches" "desktop-apps" "desktop-flatpak" "desktop-network"
      "desktop-locale" "desktop-theme" "desktop-luciole" "desktop-noctalia" "desktop-umbriel"
      "hardware-intel-arc" "audio-lowlatency"
      "dev" "dev-tools" "gaming" "docker" "performance" "alerts" "monitoring" "llama-cpp" "open-webui"
    ];
    homeModules = [
      "base" "desktop-shell" "desktop-cli" "desktop-flatpak" "desktop-kitty" "desktop-media"
      "desktop-network" "desktop-social" "desktop-theme" "desktop-zen"
      "desktop-luciole" "desktop-noctalia" "desktop-umbriel" "dev" "gaming"
    ];
  };

  # Conteúdo específico: hardware e identidade desta máquina.
  flake.modules.nixos.beta = { networking.hostName = "beta"; /* ... */ };
}
```

Coloque `hardware-configuration.nix` e `disk-config.nix` em `hosts/beta/` (sem
prefixo `_` — eles se registram em `flake.modules.nixos.beta`) e rode `git add hosts/beta`.
Cada feature nova precisa ser adicionada ao manifesto de **cada** host que deve
recebê-la — é o preço de ter o "o que roda aqui" legível em um arquivo.

---

<div align="center">

**Declarativo, Reprodutível & Self-Hosted com ❄️ NixOS**

</div>
