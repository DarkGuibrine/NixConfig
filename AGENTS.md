# AGENTS.md — Guia para IAs neste repositório NixOS (`/etc/nixos`)

Este repositório gerencia a infraestrutura declarativa de **Alfa** (Desktop/Workstation/Gaming/IA `x86_64-linux`) e **omega** (VPS Headless `aarch64-linux`) usando NixOS Flakes com **Lix**, **flake-parts**, **import-tree** (padrão dendritic) e **flake-file**.

---

## 1. Regras de Ouro (leia antes de editar qualquer arquivo)

1. **NUNCA edite `flake.nix` diretamente.**
   - `flake.nix` é gerado automaticamente pelo `flake-file`.
   - Para adicionar, remover ou alterar inputs, edite `modules/flake/inputs.nix` e execute:
     ```bash
     nix run .#write-flake
     ```
     *(No Fish do usuário existe o alias `flakeadd`, que também roda `nix flake lock`.)*
2. **Preserve o `follows` dos inputs com cache próprio e não atualize o `flake.lock` à toa.**
   - `nixpkgs` segue `chaotic/nixpkgs` (garante cache binário para `linuxPackages_cachyos`, `zfs_cachyos`, `chaotic.mesa-git` e `Proton-CachyOS`).
   - Inputs como `niri`, `umbriel`, `noctalia` e `noctalia-greeter` intencionalmente **não** usam `follows = "nixpkgs"` para manter compatibilidade com seus caches no Cachix. Não adicione `follows` neles.
   - Nunca rode `nix flake update` global sem pedido explícito; para atualizar apenas um input, use `nix flake update <input>`.
3. **Arquivos novos precisam estar rastreados pelo Git.**
   - Como o flake lê a árvore Git, qualquer arquivo `.nix` novo criado precisa de `git add <arquivo>` antes de rodar `nix flake check`, `nix build` ou `nh os switch`.
4. **Respeite o `import-tree` (padrão dendritic).**
   - Todo arquivo `.nix` dentro de `modules/` é importado automaticamente como módulo `flake-parts`.
   - Arquivos ou pastas com prefixo `_` (ex.: `_hardware-configuration.nix`, `_disk-config.nix`) são ignorados pelo `import-tree` e devem ser importados explicitamente onde forem usados.
5. **Um dono por domínio (System + Home Manager juntos).**
   - Cada arquivo em `modules/roles/desktop/apps/`, `modules/roles/desktop/interfaces/`, `modules/alfa/hardware/` e `modules/alfa/services/` declara lado a lado `nixos` e `home` daquela feature. Não espalhe pacotes ou configs da mesma área em vários arquivos.
6. **Use o MCP `nixos` antes de chutar opções ou pacotes.**
   - Antes de assumir o nome de uma opção do NixOS, Home Manager ou pacote no `nixpkgs-unstable`, consulte o servidor MCP `nixos` (`nix` / `nix_versions`).
7. **Nunca exponha segredos em texto plano.**
   - Segredos usam `sops-nix` + `age` em `secrets/{alfa,omega,common}.yaml`, seguindo as regras de `.sops.yaml` (`omega` não tem permissão para descriptografar `secrets/alfa.yaml`).
   - Nunca rode `sops -d` para colar segredos em respostas ou arquivos `.nix`.
8. **SEMPRE faça commit das suas alterações ao concluir.**
   - Toda tarefa que modificar arquivos do repositório deve terminar com um `git commit` limpo após passar pelo checklist de validação (veja a **Seção 5**).

---

## 2. Arquitetura do Repositório

A orquestração central fica em `modules/flake/hosts.nix`:

- **`common.nixos` / `common.home`** (`modules/common/`): aplicado automaticamente a todos os hosts (`inventory.nix`, `base.nix`, `caches.nix`, `nix.nix`, `security.nix`, `services.nix`, `shell.nix`).
- **`roles.<nome>.nixos` / `roles.<nome>.home`** (`modules/roles/`): perfis reutilizáveis ativados por host via `roles = [ ... ]`:
  - `desktop`: interfaces Wayland/DEs, Stylix, Noctalia, rede, apps gráficos e CLI do usuário.
  - `dev`: ferramentas de desenvolvimento, LSPs, `direnv` + `nix-direnv`, Zed, Antigravity, OpenCode, etc.
  - `gaming`: Steam, Gamescope, Gamemode, LatencyDevil, AAGL, MangoHud.
  - `docker`: daemon Docker com `autoPrune` e rotação de logs.
- **`hosts.<nome>`** (`modules/alfa/`, `modules/omega/`): configurações exclusivas de hardware, boot, storage e serviços daquele host.

### Onde colocar novos módulos (e formato *dendritic*)
- **Todos os hosts (`Alfa` e `omega`)** → `modules/common/` (lembrando que `omega` é `aarch64-linux` headless com `homeUser = null`: não coloque dependências gráficas ou de `home` em `common`).
- **Perfil reutilizável** (`desktop`, `dev`, `gaming`, `docker`) → `modules/roles/<role>/`.
- **Exclusivo de uma máquina** → `modules/alfa/` ou `modules/omega/`.

Todo `.nix` em `modules/` (sem prefixo `_`) é um módulo **flake-parts**, não um módulo NixOS direto. Esqueleto mínimo:
```nix
{ ... }:
{
  roles.desktop.nixos = { pkgs, ... }: {
    # opções NixOS
  };
  roles.desktop.home = { pkgs, ... }: {
    # opções Home Manager
  };
}
```

### `specialArgs` / `extraSpecialArgs` disponíveis nos módulos
Todos os módulos `nixos` e `home` recebem automaticamente:
- `inputs`
- `inventory` (chaves SSH centralizadas, CIDR do NetBird `100.64.0.0/10`, domínio `darkgui.com.br`)
- `hostMonitor` (`name`, `width`, `height`, `refresh`, `mode`)
- `hostUser` (nome do usuário do Home Manager, ou `null` em hosts headless como `omega`)

---

## 3. Convenções & Armadilhas Específicas deste Setup

### Desktop & Wayland (`Alfa`)
- **Seletor único de interface:** altere a opção `desktop` em `modules/roles/desktop/interfaces/default.nix` (atualmente `umbriel`). Apenas a interface selecionada é ativada.
- **Noctalia Shell:** sobe automaticamente via `programs.noctalia.systemd.enable = true` (`noctalia.service`). Não adicione `autostart` duplicado nos compositores.
- **Greeter:** compositores Wayland usam `noctalia-greeter` (`greetd`) com sincronização dinâmica de tema/wallpaper; não fixe `wallpaper` ou `theme_mode` em `greeter.toml` porque isso sobrescreve o `sync.toml`.

### Kernel, GPU & Gaming (`Alfa`)
- **Scheduler de CPU:** `scx_lavd --autopilot` está ativo. **Não** habilite `ananicy-cpp`, pois entra em conflito com `scx_lavd`.
- **IA Local:** `llama.cpp` server Vulkan roda em `127.0.0.1:8080` (`modules/alfa/services/ai.nix`).

### Shell, Segurança & Rede (`common` e `omega`)
- **Home Manager (`useGlobalPkgs = true`):** nunca defina `nixpkgs.config.*` ou `nixpkgs.overlays` dentro de módulos `home`; overlays e `allowUnfree` ficam apenas no nível `nixos`.
- **Fish + Bash:** Fish é o shell interativo padrão. O `bash.interactiveShellInit` em `modules/common/shell.nix` só troca para Fish em sessões interativas fora de `IN_NIX_SHELL` e sem `BASH_EXECUTION_STRING` para não quebrar `scp`, `rsync`, `deploy-rs` e `nix develop`. Preserve essa guarda.
- **Acesso & Firewall:** `sudo-rs` (`execWheelOnly`), OpenSSH apenas por chave (`PermitRootLogin = "no"`), Fail2ban com `ignoreIP` na malha NetBird (`100.64.0.0/10`). No `omega`, portas administrativas e DNS ficam restritas à interface `wt0` (NetBird).
- **Mudanças de alto risco:** tenha cuidado extra ao alterar `_hardware-configuration.nix`, `_disk-config.nix`, `lanzaboote`/boot, regras de firewall, SSH ou interface `wt0` (NetBird), pois podem impedir o boot ou trancar o acesso remoto ao `omega`.

---

## 4. Checklist de Validação (rode antes de commitar)

Sempre que editar arquivos `.nix`, execute na raiz `/etc/nixos`:

1. Se alterou `modules/flake/inputs.nix`:
   ```bash
   nix run .#write-flake
   ```
2. Se criou arquivos novos (necessário para o flake enxergá-los):
   ```bash
   git add <novos-arquivos>
   ```
3. Formatar (`nixfmt` + `deadnix`):
   ```bash
   nix fmt
   ```
4. Verificar lint (esperado: 0 avisos):
   ```bash
   nix develop -c statix check .
   ```
5. Validar avaliação do flake (inclui `deployChecks` de todos os sistemas) sem compilar:
   ```bash
   nix flake check --no-build --all-systems
   ```
6. *(Opcional, recomendado em mudanças de boot, rede, systemd ou módulos complexos)* Testar o build sem criar symlink `result` no repo:
   ```bash
   nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --no-link
   ```
   *(Para `omega`, substitua `Alfa` por `omega`, ou use `--dry-run` se não houver builder remoto/binfmt `aarch64` disponível.)*

> **Nota sobre build/switch:** só execute `nh os switch` (local no `Alfa`) ou `deploy /etc/nixos#omega` / `deploy /etc/nixos#Alfa` (remoto via `deploy-rs` com `magicRollback`) se o usuário pedir explicitamente para aplicar a configuração. Quando fizer switch/deploy, use `nvd diff` se quiser inspecionar exatamente o que mudou entre gerações.

---

## 5. Política de Git & Commit Obrigatório

Ao concluir qualquer alteração válida no repositório, **sempre crie um commit** antes de responder ao usuário (a menos que o usuário peça explicitamente para não commitar):

1. **Inspecione antes de stagear:**
   ```bash
   git status -s
   ```
   - Garanta que não há arquivos temporários, symlinks `result` ou segredos descriptografados.
   - Se houver alterações antigas do usuário que não fazem parte da sua tarefa, faça `git add` **apenas dos arquivos que você criou ou modificou** (evite `git add -A` cego).
2. **Crie um commit atômico com Conventional Commits:**
   - Formato: `<tipo>(<escopo>): <descrição curta no imperativo>`
   - Exemplos:
     - `feat(alfa): adicionar serviço X`
     - `fix(omega): ajustar regra de firewall na wt0`
     - `chore(flake): atualizar inputs e regenerar flake.nix`
     - `docs(agents): atualizar fluxo de commit e validação`
   - **Nunca** use `git commit --no-verify` se os hooks do `git-hooks` (`treefmt` / `statix`) apontarem algo — corrija o problema, refaça o `git add` e commite novamente.
3. **Limites de segurança no Git:**
   - **Nunca** execute `git push`, `git reset --hard`, `git rebase` ou `git commit --amend` em commits já existentes sem pedido explícito do usuário.
   - Se a validação falhar e você não conseguir corrigir a tempo, **não** commite código quebrado; informe o erro ao usuário.

---

## 6. Estilo de Código e Documentação

- Escreva comentários e descrições de opções em **Português (PT-BR)**, de forma concisa, explicando o *porquê* de decisões não-óbvias (ex.: por que um `lib.mkForce` é necessário).
- Prefira reutilizar helpers e padrões já existentes no repo (`inventory`, `hostMonitor`, `hostUser`, `lib.mkIf`, `lib.mkDefault`) em vez de duplicar valores.
- Se adicionar ou remover hosts, roles, inputs relevantes ou serviços no `omega`/`Alfa`, atualize também o `README.md` para mantê-lo fiel ao estado atual.
