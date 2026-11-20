# AGENTS.md — Guia Estrito de Arquitetura, Segurança e Operação (`/etc/nixos`)

Este repositório gerencia declarativamente a infraestrutura multi-host de **Alfa** (Workstation Desktop/Dev/Gaming/IA `x86_64-linux`) e **omega** (VPS Headless `aarch64-linux`) utilizando **Lix**, **flake-parts**, **import-tree** e **flake-file**.

Qualquer agente de IA ou automação operando neste repositório **DEVE** seguir integralmente todas as diretrizes abaixo antes de propor ou editar qualquer arquivo.

---

## 1. Regras Invioláveis (Leia Antes de Qualquer Ação)

1. **NUNCA edite `flake.nix` manualmente.**
   - `flake.nix` é gerado automaticamente pelo `flake-file` a partir de `modules/flake/inputs.nix`.
   - Sempre que alterar inputs ou outputs em `modules/flake/inputs.nix`, regenere com:
     ```bash
     nix run .#write-flake
     ```
     *(No Fish existe o alias `flakeadd`, que executa `nix run .#write-flake && nix flake lock`.)*
2. **Preserve a estratégia de cache binário nos inputs (`follows`).**
   - `nixpkgs` segue `chaotic/nixpkgs` (garante cache binário para `linuxPackages_cachyos`, `zfs_cachyos`, `chaotic.mesa-git` e `Proton-CachyOS`).
   - Inputs com Cachix dedicado ou pinagem estrita de bibliotecas (`niri`, `umbriel`, `noctalia`, `noctalia-greeter`, `luciole`) **NÃO** devem usar `inputs.nixpkgs.follows = "nixpkgs"`, caso contrário perderão compatibilidade binária/API (ex.: `gdk-pixbuf` + `glycin` no `luciole`) e compilarão do zero.
   - Demais inputs auxiliares (`home-manager`, `flake-parts`, `treefmt-nix`, `git-hooks`) devem seguir as instâncias raiz para evitar duplicatas no `flake.lock`.
   - Nunca execute `nix flake update` global sem solicitação explícita; atualize inputs específicos com `nix flake update <input>`.
3. **Respeite o auto-import do `import-tree` e o rastreamento Git.**
   - Apenas `./modules` e `./hosts` são auto-importados pelo `import-tree` como módulos `flake-parts`.
   - Todo arquivo ou pasta com prefixo `_` (`_hardware-configuration.nix`, `_disk-config.nix`, `_cloud-backup.nix`) é **ignorado** pelo `import-tree` e deve ser importado explicitamente onde for usado.
   - `pkgs/` e `overlays/` ficam na raiz fora do `import-tree` pois exportam derivações e overlays puros, nunca módulos `flake-parts`.
   - Qualquer arquivo novo criado precisa de `git add <arquivo>` antes de `nix flake check`, `nix build` ou `nh os switch`.
4. **Separação estrita entre NixOS, Home Manager, Hosts e Pacotes.**
   - `modules/nixos/`: define exclusivamente opções de sistema (`common.nixos` ou `roles.<role>.nixos`).
   - `modules/home-manager/`: define exclusivamente opções de usuário (`common.home` ou `roles.<role>.home`). Nunca coloque `nixpkgs.config.*` ou `nixpkgs.overlays` dentro do Home Manager (`useGlobalPkgs = true`).
   - `hosts/<host>/`: configurações específicas de máquina (`hosts.Alfa.*`, `hosts.omega.*`), sem acoplamento cruzado entre desktop e VPS.
   - `pkgs/` + `overlays/default.nix`: todo script/pacote customizado reutilizável deve morar em `pkgs/<nome>.nix` via `callPackage`, exposto pelo `overlays/default.nix` e `perSystem.packages`.
5. **Consulte o MCP `nixos` antes de assumir opções ou pacotes.**
   - Nunca invente nomes de opções NixOS/Home Manager ou atributos de pacotes. Verifique sempre no servidor MCP `nixos` (`nix` / `nix_versions`) contra o canal `unstable`.
6. **Tolerância zero para exposição de segredos.**
   - Segredos residem criptografados em `secrets/{alfa,omega,common}.yaml` via `sops-nix` + `age`, regidos por `.sops.yaml`.
   - **Nunca** execute `sops -d` para exibir, copiar ou colar valores descriptografados em respostas, logs, commits ou arquivos `.nix`.
   - Nunca adicione chaves privadas (`*.key`, `*.pem`, `*.sec`, `id_ed25519`), `.env` em texto plano ou symlinks `result*` ao Git.
7. **SEMPRE valide e faça commit atômico ao concluir modificações.**
   - Nenhuma alteração em arquivos do repositório está concluída até passar pelo checklist completo da **Seção 5** e receber um `git commit` limpo (salvo instrução explícita em contrário do usuário).

---

## 2. Arquitetura e Estrutura de Diretórios

A composição central ocorre em `modules/flake/hosts.nix`, unindo três camadas desacopladas por host:

```text
/etc/nixos/
├── flake.nix                       # GERADO — `nix run .#write-flake`
├── flake.lock                      # Lockfile de versões dos inputs
├── .sops.yaml                      # Políticas de chaves age por arquivo de segredo
├── .forgejo/workflows/             # Pipelines CI/CD (check.yml e update.yml)
├── secrets/                        # Segredos criptografados (alfa.yaml, omega.yaml)
├── pkgs/                           # Derivações locais (callPackage: topmem, kerver, game-performance, zink-run)
├── overlays/                       # Overlay central injetado em todas as nixosConfigurations
├── hosts/                          # Camada 3: Identidade, hardware e serviços exclusivos de cada host
│   ├── alfa/                       # Workstation x86_64-linux (homeUser = "gui")
│   │   ├── default.nix
│   │   ├── sops.nix
│   │   ├── hardware/               # _hardware-configuration, boot, storage, gpu, audio, peripherals, tuning
│   │   └── services/               # ai, containers, harmonia, immich, monitoring, streaming, virtualization
│   └── omega/                      # VPS Headless aarch64-linux (homeUser = null)
│       ├── default.nix
│       ├── _hardware-configuration.nix
│       ├── _disk-config.nix
│       ├── firewall.nix
│       ├── packages.nix
│       ├── sops.nix
│       ├── sysctl.nix
│       └── services/               # _cloud-backup, atuin, beszel, crowdsec, forgejo, gatus, glance, harmonia,
│                                   # karakeep, miniflux, netbird, ntfy, podman, postgres, restic, searxng,
│                                   # syncthing, technitium, traefik, vaultwarden
└── modules/
    ├── flake/                      # Núcleo flake-parts: inputs.nix, hosts.nix, inventory.nix, topology.nix
    ├── nixos/                      # Módulos puros do sistema operacional (NixOS)
    │   ├── common/                 # Camada 1 (SO): base, caches, nix, security, services, shell
    │   └── roles/                  # Camada 2 (SO): desktop/, dev.nix, docker.nix, gaming.nix
    └── home-manager/               # Módulos puros de usuário (carregados apenas quando homeUser != null)
        ├── common/                 # Camada 1 (HM): stateVersion, fileOverlapResolution, backupFileExtension
        └── roles/                  # Camada 2 (HM): desktop/ (+ assets/ e interfaces/), dev.nix, gaming.nix
```

### Esqueleto Padrão dos Módulos (`flake-parts`)

Todo arquivo `.nix` sem prefixo `_` em `modules/` ou `hosts/` é um módulo `flake-parts`:

```nix
# Em modules/nixos/roles/<role>.nix:
{
  roles.desktop.nixos = { pkgs, ... }: {
    # Apenas opções NixOS
  };
}

# Em modules/home-manager/roles/<role>.nix:
{
  roles.desktop.home = { pkgs, ... }: {
    # Apenas opções Home Manager
  };
}

# Em hosts/<host>/<dominio>.nix:
{
  hosts.Alfa.nixos = { inventory, pkgs, ... }: {
    # Opções NixOS exclusivas do host Alfa
  };
}
```

### Argumentos Injetados Automaticamente (`specialArgs` / `extraSpecialArgs`)
Todos os submódulos `nixos` e `home` recebem:
- `inputs`: todos os flake inputs declarados em `modules/flake/inputs.nix`.
- `inventory`: domínio (`darkgui.com.br`), faixa NetBird (`100.64.0.0/10`), IPs (`omega`, `alfa`), chaves SSH e chaves `age` (`modules/flake/inventory.nix`).
- `hostMonitor`: `{ name, width, height, refresh, mode }` do output principal do host.
- `hostUser`: string do usuário principal (`"gui"` no `Alfa`) ou `null` em hosts headless (`omega`).

---

## 3. Guia de `sops-nix`, Pacotes Customizados e Overlays

### Como Gerenciar Segredos com `sops-nix`
1. **Escopo estrito de descriptografia (`.sops.yaml`):**
   - `secrets/omega.yaml`: segredos exclusivos da VPS `omega`.
   - `secrets/alfa.yaml`: segredos exclusivos da workstation `Alfa` (`omega` **não** possui chave para descriptografá-lo).
   - `secrets/common.yaml`: segredos compartilhados por toda a malha.
   - Em ambos os hosts, a descriptografia no boot usa exclusivamente `/etc/ssh/ssh_host_ed25519_key` (`0600 root:root`), sem depender de `/home` montado nem chaves de usuário sem passphrase.
2. **Consumo seguro em módulos NixOS:**
   - Declare o segredo em `sops.secrets."<escopo>/<chave>" = { owner = "..."; };`.
   - Para serviços que exigem arquivos `.env` (containers Podman/Docker, Miniflux, SearXNG, Vaultwarden, rclone), utilize **`sops.templates."<nome>.env"`** com `config.sops.placeholder."<escopo>/<chave>"` e injete via `environmentFile` / `environmentFiles` — **nunca** interpole segredos em `environment = { ... }` (que vai em texto plano para `/nix/store`, legível por qualquer usuário local).
   - Ao rotacionar ou adicionar destinatários em `.sops.yaml`, execute `sops updatekeys secrets/<arquivo>.yaml`.

### Como Criar Pacotes Customizados e Overlays
1. Crie a derivação isolada em `pkgs/<nome>.nix` recebendo apenas suas dependências explícitas (`{ lib, writeShellScriptBin, ... }: ...`).
2. Registre-a em `pkgs/default.nix` via `pkgs.callPackage ./<nome>.nix { }`.
3. O `overlays/default.nix` expõe automaticamente todos os pacotes de `pkgs/` em `pkgs.<nome>` para todas as `nixosConfigurations`, além de publicá-los em `.#packages.<system>.<nome>`.

---

## 4. Matriz de Risco Operacional & Armadilhas Conhecidas

Antes de modificar áreas críticas, avalie obrigatoriamente os impactos abaixo:

| Domínio Crítico | Regra de Segurança Operacional |
| :--- | :--- |
| **SSH & Firewall (`omega`)** | O `omega` hospeda o próprio servidor de coordenação NetBird. **Mantenha a porta `22/tcp` pública aberta** em `hosts/omega/firewall.nix` (protegida por chave ed25519 + Fail2ban + CrowdSec): fechá-la trancará o acesso SSH caso o container NetBird falhe. No CrowdSec (`hosts/omega/services/crowdsec.nix`), mantenha a LAPI em `127.0.0.1:8085` (evitando colisão com o Vaultwarden em `:8080`) e preserve a whitelist de `127.0.0.0/8`, `172.30.0.0/24` e `100.64.0.0/10`. |
| **DNS & Quadlets no `omega` (`172.30.0.53`)** | `omega` gerencia containers e a bridge `netbird` via `quadlet-nix` (`dns-server.service`, `netbird-*.service`, `netbird-network.service`) e usa `dns-server` (Technitium) como resolver primário. **Nunca** configure `pull = "newer"` ou `pull = "always"` em `dns-server` / `netbird-*` (use `pull = "missing"` e deixe o `podman-auto-update.timer` atualizar com o DNS rodando) e preserve a tabela `nftables` `omega-dns-isolation`. |
| **Binds em IPs da `wt0`** | Serviços vinculados diretamente aos IPs `100.104.x.x` (`Immich`, `Atuin`, `Syncthing`, `Beszel Agent`) dependem de `"net.ipv4.ip_nonlocal_bind" = 1` (ou `FreeBind = true` em sockets `systemd`) para subir no boot antes do handshake WireGuard. |
| **Boot, Disco & ZFS** | Extrema cautela em `_hardware-configuration.nix`, `_disk-config.nix`, `lanzaboote` (`/var/lib/sbctl`) e datasets ZFS. No `Alfa`, o Docker usa `overlay2` (nativo no OpenZFS 2.2+) com `bindsTo = [ "zfs-mount.service" ]`. |
| **CPU Scheduler (`Alfa`)** | `scx_lavd` (`scx-loader`, modo `Auto`) e `amd_pstate=active` estão ativos. **Não** ative `ananicy-cpp`, `system76-scheduler` nem `renice`/`governor` manual no `gamemode` (use `game-performance` para alternar o `power-profiles-daemon`). |
| **Wayland, Noctalia & Greeter** | Altere a interface gráfica apenas via `options.desktop` em `modules/nixos/roles/desktop/interfaces/default.nix`. O `noctalia.service` sobe via systemd HM (sem `autostart` duplicado nos compositores), e `greeter.toml` não deve fixar `wallpaper`/`theme_mode` para preservar o `sync.toml`. |
| **Shell Fish + Bash** | Preserve a guarda `[[ $- == *i* && -z "${BASH_EXECUTION_STRING:-}" && -z "${IN_NIX_SHELL:-}" ]]` em `modules/nixos/common/shell.nix` para não quebrar `deploy-rs`, `scp`, `rsync` e `nix develop`. |
| **IA, `ai-memory` & Antigravity (`Alfa`)** | `modules/home-manager/roles/dev.nix` gerencia apenas `systemd.user.services.ai-memory`, `ai-memory-wiki-backup.timer`, `programs.mcp.servers` (Zed/OpenCode) e `home.file.".gemini/AGENTS.md"`. **Não** gerencie `~/.gemini/config/` via `home.file` para preservar a edição automática pelo Antigravity (`mcp_config.json`, `hooks.json`, `plugins/`). |

---

## 5. Checklist Obrigatório de Validação (Antes de Sugerir ou Commitar)

Execute sempre na raiz `/etc/nixos` nesta ordem exata:

1. **Sincronizar `flake.nix`** *(se alterou `modules/flake/inputs.nix`)*:
   ```bash
   nix run .#write-flake
   ```
2. **Rastrear novos arquivos no Git** *(obrigatório para avaliação de Flakes)*:
   ```bash
   git add <arquivos-criados-ou-movidos>
   ```
3. **Formatar código e verificar bindings mortos (`nixfmt-rfc-style` + `deadnix`)**:
   ```bash
   nix fmt
   ```
4. **Executar análise estática (`statix` e `deadnix` estrito — esperado: 0 avisos)**:
   ```bash
   nix develop -c statix check .
   nix develop -c deadnix --fail .
   ```
5. **Auditar segurança de segredos e árvore Git**:
   - Verifique `git status -s` (ausência de `result*`, `.env`, chaves privadas ou segredos descriptografados).
   - Se referenciou uma nova chave SOPS em `hosts/omega/`, confirme que a chave criptografada correspondente existe em `secrets/omega.yaml` (ou possui fallback declarativo) para não quebrar o `sops-install-secrets` no deploy.
6. **Validar avaliação completa do Flake e `deployChecks` (todas as arquiteturas)**:
   ```bash
   nix flake check --no-build --all-systems
   ```
7. **Executar dry-build das configurações de host (`Alfa` e `omega`)**:
   ```bash
   nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --dry-run --no-link
   nix build .#nixosConfigurations.omega.config.system.build.toplevel --dry-run --no-link
   ```

> **Aplicação Real (`switch` / `deploy`):** Só execute `nh os switch` (local no `Alfa`) ou `deploy /etc/nixos#omega` (remoto com `magicRollback`) quando o usuário solicitar explicitamente aplicar no sistema em execução.

---

## 6. Convenções de Código Nix & Política de Git

- **Idioma e Comentários:** Comentários e `description` de opções em **Português (PT-BR)**, concisos e focados no *porquê* técnico (ex.: razão de um `lib.mkForce` ou workaround de kernel/driver).
- **Estilo Declarativo:** Prefira `lib.mkIf`, `lib.mkMerge`, `lib.mkDefault` e dados centralizados de `inventory`, `hostMonitor` e `hostUser` em vez de strings mágicas repetidas; use `lib.mkForce` apenas quando estritamente necessário e documentado.
- **Commits Atômicos (Conventional Commits):**
  - Formato: `<tipo>(<escopo>): <descrição curta no imperativo>` (`feat`, `fix`, `refactor`, `perf`, `security`, `ci`, `docs`, `chore`).
  - Adicione ao stage apenas os arquivos pertinentes à tarefa; **nunca** use `git commit --no-verify`, `git push`, `git reset --hard`, `git rebase` ou `git commit --amend` em commits publicados sem pedido explícito.
  - Sempre que adicionar/remover hosts, roles, serviços ou alterar fluxos operacionais, mantenha o `README.md` sincronizado.
