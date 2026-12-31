# 03 · Bugs, Regressões e Workarounds

Voltar ao [[00-INDEX]]. Arquitetura → [[01-ARQUITETURA-E-HOSTS]]. Decisões → [[02-MODULOS-E-DECISOES]].

> Regra: se um workaround for removido, atualize esta nota **e** o comentário no código.
> Formato: **Sintoma → Causa → Correção → Evidência**.

---

## Tooling / CI

### `graphify cluster-only` falha com “No module named graphify”

* **Sintoma:** `graphify cluster-only .` (ou `extract`/`update`) aborta com `python3.x: No module named graphify`.
* **Causa:** comandos que fixam `PYTHONHASHSEED` fazem `os.execvpe(sys.executable, "-m graphify")`; o wrapper do nixpkgs injeta `sys.path` via bootstrap, que se perde no re-exec.
* **Correção:** exportar `PYTHONHASHSEED=0` antes da chamada (o graphify não re-executa) — já feito em `pkgs/graphify-nix.nix`. Alternativa manual: wrapper `graphify-python` gerado em `modules/dev/ai/memory.nix` (`~/.local/bin/graphify-python`).
* **Evidência:** `pkgs/graphify-nix.nix`, `modules/dev/ai/memory.nix`.

### Graphify ignora arquivos `.nix`

* **Sintoma:** grafo só com `README.md`/workflows; nenhum módulo Nix.
* **Causa:** `graphify/detect.py` não lista `.nix` em `CODE_EXTENSIONS`; `.graphifyrc` só remapeia para linguagens já suportadas (não existe alias `nix`).
* **Correção:** `ai/graphify-nix.py` faz a extração estrutural e escreve `graphify-out/graph.json`; `graphify cluster-only` só clusteriza. Não tente `language.nix=.md`/`.json` (gera lixo).
* **Evidência:** `.graphifyrc`, `ai/graphify-nix.py`.

### `nix flake check` “não vê” arquivo novo

* **Sintoma:** módulo novo é ignorado ou `path ... does not exist in Git`.
* **Causa:** o avaliador de flakes copia apenas arquivos rastreados; `warn-dirty = false` esconde o aviso.
* **Correção:** `git add -N <arquivo>` (ou `git add`) antes de avaliar. Idem para `ai/brain/`, `pkgs/graphify-nix.*`, `.graphifyrc`.
* **Evidência:** `modules/system/nix.nix` (`warn-dirty = false`), CI `check.yml`.

### Jobs do Forgejo estouram timeout ou falham com `/tmp` cheio

* **Sintoma:** `Update tack pins, Dry-Build & Verify All Hosts` é cancelado pelo runner (`exceeds the maximum run time`, run 176/ID 191) e o agendamento seguinte falha com `fatal: write error: Não há espaço disponível no dispositivo` ao buscar input Git (run 177/ID 192).
* **Causa:** cada job cria um `CI_HOME` novo em `/tmp` (tmpfs privado do `forgejo-runner-omega`, 12 GiB); o cache `~/.cache/nix/gitv3` da avaliação baixa packs de inputs como `windows-rs` (~2,1 GiB) e nunca era removido. Os diretórios `forgejo-ci-home*` se acumularam e encheram o tmpfs; cada execução ainda refazia o download do zero.
* **Correção:** manter o `HOME` temporário por execução, mas apontar `XDG_CACHE_HOME` para o `StateDirectory` do runner em disco (`/var/lib/forgejo-runner/omega/.cache`), onde o cache Nix é reutilizado; limpar `forgejo-ci-home.*` antigos (>3 h) no checkout, remover o `HOME` no fim do job, centralizar o bootstrap em `.forgejo/scripts/ci-env.sh`, pular os passos Nix pesados do `check.yml` em commits só de docs (`*.nix`, `.tack/` e `.forgejo/` disparam validação), trocar a avaliação dupla (`nix-eval-jobs` + dry-build) por um único `nix flake check --no-build --all-systems` e ampliar os timeouts para 30/35 min (`check.yml`/`update.yml`).
* **Evidência:** `.forgejo/workflows/{check,update}.yml`, logs dos runs 176/177 do Forgejo, `df -h /tmp` no omega (11 GiB/12 GiB antes da limpeza).

### `Automated Flake Update` falha em `base16.nix` sem `nixpkgs`

* **Sintoma:** `Update tack pins, Dry-Build & Verify All Hosts` falha em `nix flake check` com `function 'outputs' called without required argument 'nixpkgs'` ao avaliar `base16` via `stylix` (URL do run 206, job 221 do Forgejo).
* **Causa:** o `stylix` `cb2396d` passou a declarar `base16.inputs.nixpkgs.follows = "nixpkgs"`, exigido pelo `base16.nix` `6f25db30` (usado só no `formatter`). O Nix entrega inputs adicionados por follows via lock, mas o resolver do `tack` (`.tack/default.nix`, `mkCallerNodes`) só percorre `raw.inputs` do `flake.nix` transitivo e não passa `nixpkgs` ao `base16`.
* **Correção:** pin `base16` na rev anterior `75ed5e5e3fce37df22e49125181fa37899c3ccd6` (`frozen = true`) e `[inputs.stylix.follows] base16 = "base16"` em `.tack/pins.toml`; `lib`/`nixosModule`/`homeManagerModule` são equivalentes (a diferença é só o `formatter`). Remover quando o tack passar a repassar inputs do lock.
* **Evidência:** `.tack/pins.toml`, `.tack/pins.lock.json`, log do job 221 (`/api/v1/repos/DarkGui/NixConfig/actions/jobs/221/logs`), `nix flake check --no-build --all-systems` OK com `stylix cb2396d` + `base16 75ed5e5`.

### `Automated Flake Update` falha com pacote/opção removidos no nixpkgs

* **Sintoma:** `Update tack pins, Dry-Build & Verify All Hosts` falha em `nix flake check` com `antigravity-acp has been deprecated by the Google Antigravity team in favour of antigravity-cli`; ao revalidar com os mesmos pins após remover o pacote, aparece `The option definition services.forgejo.dump ... no longer has any effect` (run 235 do Forgejo).
* **Causa:** os pins `chaotic` (nixpkgs) e `antigravity-nix` avançaram em 2026-12-31: o nixpkgs transformou `antigravity-acp` em alias com `throw` e removeu `services.forgejo.dump` (implementação considerada ineficiente/flawed).
* **Correção:** remover `antigravity-acp` de `modules/dev/ai/packages.nix` (sem consumidor; o `google-antigravity-cli` do `antigravity-nix` continua fornecendo `agy`); recriar em `hosts/omega/services/forgejo.nix` o serviço/timer `forgejo-dump` com `forgejo dump --type zip` (usuário `forgejo`, `WorkingDirectory`/tmpfiles em `/var/backup/forgejo` com expurgo `30d`, `OnCalendar = "04:31"`, `OnSuccess`/`OnFailure` preservados); atualizar `.tack/pins.lock.json` no mesmo lote.
* **Evidência:** `.tack/pins.lock.json`, `modules/dev/ai/packages.nix`, `hosts/omega/services/forgejo.nix`, log do job 0 do run 235, `nix flake check --no-build --all-systems` OK e dry-builds de Alfa/omega OK.

### `nix fmt` reclama de `_hardware-configuration.nix`

* **Sintoma:** `nixfmt` reescreve hardware config e polui o diff.
* **Causa:** arquivo gerado por `nixos-generate-config`.
* **Correção:** `treefmt.settings.formatter.nixfmt.excludes = [ "**/*hardware-configuration.nix" ]` (já configurado).
* **Evidência:** `.tack/pins.toml`.

### Sandbox Nix cega o `security-audit` do nox

* **Sintoma:** `nox security-audit` retorna `PASS` sem inspecionar `*.gradle`/fontes quando o repositório auditado está sob um caminho com `build` (ex.: `/build/...` na sandbox de build do Nix); `nox build`/`nox bisect` retornam `BLOCKED` no NixOS mesmo com `bubblewrap` no `PATH`.
* **Causa:** o filtro de diretórios ignorados comparava `Path.parts` do caminho absoluto (o prefixo `/build` casava com o diretório ignorado `build`); o sandbox do Bubblewrap só montava `/usr`, `/bin`, `/sbin`, `/lib` e `/lib64` — sem `/nix/store` — e o probe executava `/usr/bin/env`, inexistente no NixOS.
* **Correção:** comparar `relative_to(root).parts` no audit; montar `/nix/store` read-only e sondar com `/bin/sh` (o perfil `$HOME/.nix-profile` fica de fora de propósito para não reexpor `$HOME`). Corrigido no upstream (PR #14, commits `ce3b8ee` e `7c18025`); o `flake.nix` do input não usa mais `postPatch`.
* **Evidência:** `.tack/pins.toml` (`nox-extension-developer`), checks `skill-layout`, `cli-smoke` e `upstream-suite` do flake.

### Arquivo `.pre-commit-config.yaml` é um symlink para o store

* **Sintoma:** aparece como modificado/untracked.
* **Causa:** `git-hooks.nix` materializa o arquivo no `nix develop`.
* **Correção:** está no `.gitignore` — nunca versione.
* **Evidência:** `.gitignore`, `flake.nix` (git-hooks).

### OpenCode 2 falha o probe MCP 2026-07-28 em `nixos`/`ai-memory`

* **Sintoma:** logs `mcp transport error` / `MCP server process exited` com `server/discover` rejeitado (`Method not found`/literal_error).
* **Causa:** OpenCode 2 sonda a revisão MCP 2026-07-28 e cai para o handshake clássico; `mcp-nixos 3.0.2` e o bridge do `ai-memory` ainda não falam a revisão nova. O `enableMcpIntegration` do HM também gerava o formato V1 (`mcp.<nome>`), misturando versões.
* **Correção:** declarar `programs.opencode.settings.mcp.servers` em `modules/dev/ai/mcp.nix` com `protocol = "legacy"` em `nixos` e `ai-memory`, e usar `enableMcpIntegration = false` no OpenCode; `programs.mcp.servers` continua para Zed/Claude Code. Validado contra o schema do OpenCode 2 (`validateFiles.config = true`).
* **Evidência:** `modules/dev/ai/mcp.nix`, `modules/dev/ai/opencode.nix`, `/home/gui/.config/opencode/home-manager.json`.

### OpenCode 2 bloqueia acesso remoto/anexar dispositivo

* **Sintoma:** no desktop, ativar acesso remoto falha com `Blocked by configuration policy: remote access is turned off`; `opencode pair` retorna `ForbiddenError`; logs de `opencode service set remote true` repetem o erro.
* **Causa:** a policy `experimental.server.pair` com `resource = "*"` e `effect = "deny"` em `modules/dev/ai/assets/opencode/settings.json` desliga o pareamento e o túnel OpenTunnel (`opencode pair --remote`), mantendo só clientes locais no loopback.
* **Correção:** remover a policy de `settings.json`; depois aplicar a configuração e rodar `opencode service restart` (ou ativar o acesso remoto pelo app) e `opencode pair --remote --yes`. O tunnel expõe o servidor na internet com senha gerada pelo serviço.
* **Evidência:** `modules/dev/ai/assets/opencode/settings.json`, `~/.local/share/opencode/log/opencode.log`, docs `https://opencode.ai/docs/policies/#remote-access`; `opencode pair` deixa de retornar `ForbiddenError`.

### Agents do OpenCode 2 ainda em frontmatter V1

* **Sintoma:** `permission:`/`task: deny` depreciados; o V2 espera `permissions:` ordenado e a ação `subagent`.
* **Correção:** os 7 subagents em `assets/opencode/agents/` usam `permissions` V2, `model` com `#variant`, `steps` limitado e allowlist de `skill` (deny `*` + allow do domínio), reduzindo custo e prompt.
* **Evidência:** `modules/dev/ai/assets/opencode/agents/*.md`, `modules/dev/ai/opencode.nix` (comandos `/review`, `/security`, `/debug`, `/verify`, `/nix-review`).

### `sops` não encontra a identidade age do usuário

* **Sintoma:** `Failed to get the data key required to decrypt the SOPS file` / `no identity matched any of the recipients`.
* **Causa:** não existe `~/.config/sops/age/keys.txt` e a `id_ed25519` do `gui` só é aceita quando convertida; `SOPS_AGE_SSH_PRIVATE_KEY_FILE` não funciona com o `sops` 3.13 empacotado (testado: falha mesmo com a chave correta).
* **Correção:** `SOPS_AGE_KEY_CMD="ssh-to-age -private-key -i $HOME/.ssh/id_ed25519"` (definido em `home.sessionVariables`) e `SOPS_EDITOR=nano` para editar com o `nano`.
* **Evidência:** `modules/dev/default.nix`, `.sops.yaml` (recipient `gui_alfa` = `age16epccp…`), decriptação validada com saída para `/dev/null`.

---

## Kernel / GPU / Desktop (Alfa)

### Flicker/VRR instável na Arc B570

* **Sintoma:** cintilação em 144 Hz com VRR.
* **Causa:** DSB do driver `xe` no Battlemage.
* **Correção:** `xe.enable_dsb=0` + Early KMS (`initrd.kernelModules = [ "xe" ]`) para resolução nativa no initrd.
* **Evidência:** `modules/hardware/intel-arc.nix`.

### `MESA_SHADER_CACHE` crescendo sem limite

* **Sintoma:** `/var/cache` inflado por shaders.
* **Correção:** `MESA_SHADER_CACHE_MAX_SIZE = "12G"`; `ANV_SYS_MEM_LIMIT = "50"`.
* **Evidência:** `modules/hardware/intel-arc.nix`.

### Stutter e OOM em jogos/VMs/llama.cpp

* **Causa:** ARC do ZFS crescia até ~30 GiB em 32 GB de RAM; dirty pages e compactação proativa.
* **Correção:** `zfs_arc_min=1 GiB`, `zfs_arc_max=12 GiB`; `vm.dirty_bytes=256M`, `dirty_background_bytes=64M`, `dirty_writeback_centisecs=1500`, `watermark_boost_factor=0`, `compaction_proactiveness=0`, `min_free_kbytes=256M`, `max_map_count≈2^31`.
* **Evidência:** `hosts/alfa/hardware/storage.nix`, `modules/system/performance.nix`.

### ZRAM não funciona como esperado

* **Causa:** `zswap` competindo com ZRAM; swap readahead inadequado.
* **Correção:** `zswap.enabled=0`, `vm.swappiness=150`, `vm.page-cluster=0`; ZRAM 40 % `zstd` no Alfa (50 % no omega).
* **Evidência:** `modules/system/performance.nix`, `hosts/alfa/hardware/storage.nix`.

### Penalidade em split locks / watchdog consumindo PMU

* **Correção:** `kernel.split_lock_mitigate=0` (Wine/Proton), blacklist `iTCO_wdt` e `sp5100_tco`, `nowatchdog`, `kernel.nmi_watchdog=0`.
* **Evidência:** `modules/gaming/default.nix` (split lock), `modules/system/performance.nix` (watchdogs).

### `scx_lavd` + `ananicy-cpp` = prioridades conflitantes

* **Sintoma:** stutter imprevisível em jogos.
* **Correção:** `ananicy.enable = false`; `gamemode.enableRenice = false`; nada de `renice`/governor manual. Use `game-performance` para alternar `power-profiles-daemon`.
* **Evidência:** `modules/system/performance.nix`, `modules/gaming/default.nix`.

### Docker escrevendo em fallback ZFS com pool desmontado

* **Sintoma:** camadas Docker em diretório errado após falha de import do pool.
* **Correção:** `bindsTo = [ "zfs-mount.service" ]` (não `requires`) + `storageDriver = "overlay2"`.
* **Evidência:** `hosts/alfa/services/containers.nix`.

### GStreamer/GTK renderer

* **Decisão:** `GSK_RENDERER = "ngl"` para GTK4 em Wayland.
* **Evidência:** `modules/hardware/intel-arc.nix`.

### `umbriel config validate` acusa `unknown key input.mouse.scroll_wheel_step`

* **Sintoma:** `just verify-config` falha em `config invalid`; o compositor sobe mesmo assim (o schema novo ignora a chave).
* **Causa:** o rev pinado do `umbriel` (`a69b802`) usa `input.mouse.scroll_factor` (multiplicador 0.1–10.0); `scroll_wheel_step` (pixels por scroll, default 60) só existe em revisões mais novas.
* **Correção:** não use `scroll_wheel_step` com o pin atual — remova (era o default) ou use `scroll_factor`.
* **Evidência:** `modules/desktop/sessions/umbriel/default.nix`, `src/config/fields_input.cpp` do input `umbriel`.

### `Mod+<número>` não troca de workspace no Umbriel

* **Sintoma:** `Mod+1..9` (Mod = Alt) não faz nada; `umbriel msg workspace-switch 3` responde `unknown workspace: 3`.
* **Causa:** `workspace-switch <nome>` procura workspace **nomeado**; com `output.*.workspaces = "dynamic"` não existe workspace chamado `"3"`. Troca por posição exige `--index`.
* **Correção:** `"Mod+1" = "workspace-switch --index 1"` e, para mover janela, `window-move-to-workspace --index N`.
* **Evidência:** `modules/desktop/sessions/umbriel/keybinds.nix`, `docs/user/workspaces-setups.md` do input `umbriel`.

### Greeter “esquece” papel de parede / tema

* **Causa:** `greeter.toml` fixa `wallpaper`/`theme_mode` e sobrepõe `sync.toml`.
* **Correção:** não definir esses campos (ver ADR-012).
* **Evidência:** `modules/desktop/greeter.nix`.

### `scp`/`rsync`/`deploy-rs` abrem fish e falham

* **Causa:** `bash.interactiveShellInit` executando `exec fish` em shell não-interativo.
* **Correção:** guarda de interatividade em Bash (`$-` contém `i`, `BASH_EXECUTION_STRING` vazio, `IN_NIX_SHELL` vazio).
* **Evidência:** `modules/system/shell.nix`.

### `home-manager-gui.service` falha: `settings.json.bak` seria sobrescrito (Equibop)

* **Sintoma:** `Existing file '/home/gui/.config/equibop/settings.json.bak' would be clobbered by backing up .../settings.json`.
* **Causa:** o Equibop reescreve `settings.json` em runtime; o Home Manager tenta fazer backup com `backupFileExtension = "bak"` e falha porque o backup anterior nunca é removido.
* **Correção:** `force = true` nos `home.file` de `equibop/settings.json` e `equibop/settings/settings.json` (`modules/desktop/social/default.nix`) e remoção do `.bak` obsoleto.
* **Estado:** workaround removido ao migrar para Discord Phoenix e depois para Discord padrão + Equicord (2026-12-16); o Nixcord não gerencia mais `~/.config/equibop` (dados antigos preservados no disco).
* **Evidência:** `modules/desktop/social/default.nix`, `modules/system/home-base.nix`.

### `cups` quebrado no canal unstable

* **Sintoma:** avaliação falha por pacote `cups` marcado como broken.
* **Correção:** `nixpkgs.config.problems.handlers.cups.broken = "warn"` no `Alfa` (impressão desligada).
* **Evidência:** `hosts/alfa/default.nix`.

### Update automático quebra a avaliação com Nixcord 2b1cadb

* **Sintoma:** o job `Update tack pins, Dry-Build & Verify All Hosts` falha em `nix flake check` com `option programs.nixcord.discord.equicord.enable was accessed but has no value defined`, após o aviso de renomeação de `programs.nixcord.discord.enable`.
* **Causa:** o refactor de clientes opt-in do Nixcord removeu `discord.enable`/`vesktop.enable` e deixou os shims legados sem default para `discord.equicord.enable`; o alvo `nixcord` do Stylix ainda lê essas opções antigas.
* **Correção:** manter `stylix.targets.nixcord.enable = false` como guarda (o tema CSS do Stylix também é incompatível com Phoenix/GPUI, e `modules/desktop/theme.nix` usa `stylix.autoEnable = false`). Em 2026-12-16 houve migração temporária para Phoenix + Equicord, revertida por travamentos para Discord padrão + Equicord (com tema manual em `Equicord/themes/stylix.theme.css`). Em 2026-12-19, `desktop-social` migrou **exclusivamente** para Discord Phoenix com `clientMod = "sunbird"` (`programs.nixcord.config.plugins.sunbird`), removendo o Discord Electron/Equicord e o tema CSS legado.
* **Evidência:** `modules/desktop/social/{default,plugins}.nix`, `modules/desktop/noctalia/bar.nix` (`com.discord.libdiscord`), `.tack/pins.lock.json`, run 164 do Forgejo.

### Plugins no Nixcord (Discord Phoenix + Sunbird)

* **Excluídos por escolha do usuário (2026-12-19):** `spotify-tweaks` e `keyword-notify` não são habilitados no `config.plugins.sunbird`.
* **Ausentes no catálogo `sunbird` do pin atual:** `role-color-everywhere`, `show-hidden-channels`, `volume-booster` e `usrbg`.
* **Evidência:** `modules/desktop/social/plugins.nix`.

### Kernel padrão não boota após atualização (`Secure Boot`), só a especialização `eac`

* **Sintoma:** systemd-boot recusa o kernel padrão da geração nova (imagem sem assinatura válida); a especialização `eac` inicia normalmente.
* **Causa:** `extraInstallCommands` usava `find ... -exec sbctl sign -s {} +`, mas o `sbctl sign` só lê `args[0]`; quando havia mais de um `*-bzImage.efi` não-`eac`, só o primeiro era assinado. A imagem `eac` já vem assinada pela CachyOS EAC CA (e é excluída pelo `! -name '*eac*'`), por isso funciona.
* **Correção:** trocar `+` por `\;` em `hosts/alfa/hardware/boot.nix` e reinstalar o bootloader (`nh os boot`) para assinar todos os kernels.
* **Evidência:** `hosts/alfa/hardware/boot.nix`, `/var/lib/sbctl/files.json` sem o kernel novo, log do bootloader assinando só `wy652...`.

### `home-manager-gui.service` falha ao migrar `.gemini/config/skills` e quebra o Discord

* **Sintoma:** `mv: cannot move '/home/gui/.gemini/config/skills/...' ... Sistema de arquivos somente para leitura`, `home-manager-gui.service` falha e o launcher do Noctalia tenta abrir o AppImage antigo do Discord em `~/Downloads`.
* **Causa:** o Home Manager antigo tinha `~/.gemini/config/skills` como symlink para um diretório read-only do store (`hm_skills`); a geração nova cria symlinks por skill dentro do diretório. O `mv` falha no parent read-only. O `~/.local/share/applications/com.discord.libdiscord.desktop` antigo (AppImage removido) sombreava o `.desktop` do `discord-phoenix` do perfil.
* **Correção:** remover o symlink antigo (`rm ~/.gemini/config/skills`) e reativar o Home Manager; remover os `.desktop` antigos `com.discord.libdiscord*.desktop` de `~/.local/share/applications`. Estado local, sem mudança no módulo.

---

### Kiri instalado a partir de backup temporário (`wrldspawn/BACKUP_kiri`)

* **Sintoma:** o desktop KDE usa Karousel, mas o repositório oficial do Kiri (`SeniorMatt/kiri`) estava indisponível.
* **Causa/contexto:** o Kiri substitui o Karousel com tiling scrollable; o fork backup `wrldspawn/BACKUP_kiri` traz o módulo NixOS e o `nix/package.nix` para construir os efeitos contra o KWin do sistema.
* **Correção:** input `kiri` em `.tack/pins.toml` aponta para `github:wrldspawn/BACKUP_kiri` (com `nixpkgs` em `follows`); `modules/desktop/sessions/kde/` habilita `programs.kiri`, remove o Karousel, gera `[Script-kiri]` (layout/aparência do Umbriel + Stylix, atalhos `key1_`/`key2_` com Mod=Alt), atalhos de comando via `.desktop` e aplica no activation (`kiri-mode import` + `kiri-mode kiri` quando há sessão KWin). Para voltar ao oficial, trocar a URL para `github:SeniorMatt/kiri`, rodar `nix run .#tack -- update kiri` e reativar; `kiri-mode plasma` desliga o Kiri sem removê-lo.
* **Evidência:** `.tack/pins.toml`, `.tack/pins.lock.json`, `modules/desktop/sessions/kde/{default,kiri,keybinds}.nix`, `~/.config/kwinrc` (`[Plugins] kiriEnabled`, `[Script-kiri]`), `kiri-mode status --json`.
* **Detalhes:** o `kiri-mode import` decodifica escapes do KConfig, então `windowRules` precisa de `\` duplicado no `settings.conf` gerado (senão o JSON chega com `\.` inválido ao Kiri); `backgroundColor` fica vazio para não pintar sobre o papel de parede do Stylix. O Alfa voltou para o Umbriel; o perfil `desktop-kde`/Kiri permanece no repo como alternativa inativa.

## Rede / DNS / Containers (omega)

### Serviço em IP `wt0` não sobe no boot

* **Sintoma:** `cannot assign requested address` antes do handshake NetBird.
* **Correção:** `net.ipv4.ip_nonlocal_bind = 1` (ambos hosts) e, para sockets systemd, `FreeBind = true` (ex.: `llama-cpp-netbird.socket`).
* **Evidência:** `hosts/alfa/hardware/tuning.nix`, `hosts/omega/sysctl.nix`, `modules/dev/ai/llama-cpp.nix`.

### DNS do omega quebrado após reinício

* **Causa:** `nameservers = [ "172.30.0.53" ]` aponta para container; ordem de boot e `pull` importam.
* **Correção:** `dns-server.service` primeiro; containers NetBird com `After/Requires = dns-server.service`; `pull = "missing"`; `net.ipv4.ip_nonlocal_bind = 1`; NTP por IP (`162.159.200.1`/`.123`) para não depender de DNS no boot. O fallback externo (Quad9/Cloudflare) foi removido de propósito em 2026-12-31 para recursão 100% no Technitium — se o container cair, o host fica sem resolução externa até ele subir.
* **Evidência:** `hosts/omega/default.nix`, `hosts/omega/services/netbird.nix`, `podman.nix`, `hosts/omega/services/technitium.nix`.

### CrowdSec derrubando Vaultwarden / auto-ban na malha

* **Causa:** LAPI em `:8080` colidia com Vaultwarden; IPs da `wt0` eram banidos.
* **Correção:** LAPI em `127.0.0.1:8085`; whitelist `127.0.0.0/8`, `172.30.0.0/24`, `netbirdCidr` (Fail2ban `ignoreIP` idem).
* **Evidência:** `hosts/omega/services/crowdsec.nix`, `modules/system/security.nix`.

### Logs do Technitium mostram IP errado (Exit Node / peer todo em `172.30.0.1`)

* **Sintoma:** Top Clients do Technitium só mostra `172.30.0.1` (host/ponte Podman) e `172.30.0.2`, sem os IPs `100.104.x.x` dos peers NetBird.
* **Causa:** `netbird-mangle-prerouting` (prioridade `mangle`, `-150`) marca pacotes de peers com `0x1bd2x`, que tem o bit `0x2000`; o POSTROUTING do Netavark faz `masquerade` quando `meta mark & 0x2000 == 0x2000`, SNATando para `172.30.0.1`. A chain `prerouting-mangle` de `omega-dns-isolation` rodava em `mangle - 10` (`-160`), antes do NetBird, então o mark era reaplicado depois da limpeza.
* **Correção:** `prerouting-mangle` em `priority mangle + 10` (`-140`): limpa `meta mark` depois do NetBird e antes do DNAT do Netavark (`dstnat`, `-100`).
* **Evidência:** `hosts/omega/firewall.nix`; `nft list ruleset` no `omega` (marks `0x1bd20/21/22` e `meta mark & 0x2000 == 0x2000 masquerade`).

### DNS vazando para a internet pública

* **Correção:** tabela nftables `omega-dns-isolation` libera DNS apenas de `lo`, `wt0`, `podman*`, `netbird*`.
* **Evidência:** `hosts/omega/firewall.nix`.

### Gatus retorna 403 nos serviços `wt0Only`

* **Sintoma:** `ntfy`, `technitium` e `backrest` falhavam no Gatus com `403 Forbidden` (condições `[STATUS] == 200` / `< 400`), aparecendo no `access.log` do Traefik com IP de origem público do próprio `omega` (`163.176.158.134`).
* **Causa:** o DHCP da Oracle em `enp0s6` injetava `169.254.169.254` com `+DefaultRoute` no `systemd-resolved`, aparecendo junto de `172.30.0.53` em `/run/systemd/resolve/resolv.conf`. Quando `169.254.169.254` respondia primeiro, `*.darkgui.com.br` resolvia para o IP público em vez do split-horizon `100.104.151.223` (`wt0`), sendo barrado pelo middleware `wt0-only`; o pool HTTP keep-alive do Gatus mantinha a conexão aberta com `idleTimeout = 180s` do Traefik.
* **Correção:** `networking.networkmanager.settings.connection."ipv4.ignore-auto-dns" = true` + `"ipv6.ignore-auto-dns" = true`, `networking.hosts.${netbirdIps.omega}` gerado de `_catalog.nix` para todos os subdomínios `wt0Only`, e `after = [ "traefik.service" "dns-server.service" ]` em `systemd.services.gatus`.
* **Evidência:** `hosts/omega/default.nix`, `hosts/omega/services/gatus.nix`, `resolvectl status` e `/var/log/traefik/access.log`.

### Auto-ban do IP residencial ao desconectar da VPN com serviços `wt0-only` abertos

* **Sintoma:** após `netbird down` no `Alfa`, `netbird up` e `ssh`/`https` para `163.176.158.134` passaram a dar *timeout* (enquanto probes externos continuavam respondendo).
* **Causa:** abas abertas com polling automático (Grafana/Beszel/ntfy/Backrest/Technitium) continuaram batendo no Traefik pelo IP público, recebendo `403` do middleware `wt0-only` em rajada e disparando o CrowdSec (`nftables` global, bloqueando inclusive `22/tcp` e `443/tcp`) e o jail `traefik-auth` do Fail2ban (`401|403|429`).
* **Correção:** remover `403` do `traefik-auth` no Fail2ban (mantendo `401|429`) e adicionar `omega/wt0-only-403-whitelist` em `services.crowdsec.settings.parsers.s02Enrich` ignorando linhas `403` dos routers `wt0-only` derivados de `_catalog.nix`.
* **Evidência:** `hosts/omega/services/traefik.nix`, `hosts/omega/services/crowdsec.nix`, `journalctl -u netbird*` no `Alfa`.

### IPv6 externo do omega dá timeout

* **Sintoma:** havia GUA `2603:c021:c00e:a8d1:.../128` aprendida por RA e default route via `fe80::200:17ff:fe19:2df6`, mas `ping6`/`curl -6` para a internet davam 100% loss. O metadata do VNIC confirmava IPv6 GUA e o virtual router do Oracle.
* **Causa 1 (host):** `net.ipv6.conf.all.forwarding=1` (NetBird) faz o kernel zerar `accept_ra` em `enp0s6`; o endereço/rota dinâmicos deixavam de renovar e expiravam.
* **Correção 1:** `net.ipv6.conf.enp0s6.accept_ra=2` + `accept_ra_defrtr=1` em `hosts/omega/sysctl.nix`.
* **Causa 2 (OCI):** a route table já tinha `::/0 → Internet Gateway`, mas a **egress** da security list só tinha `0.0.0.0/0`. Além disso, a regra “IPv6 egress all” havia sido criada como **ingress `::/0` all** nas security lists pública e privada, abrindo todo o inbound IPv6.
* **Correção 2 (via instance principal temporária):** adicionado egress `::/0` (All, stateful) e ingress ICMPv6 type 2/code 0 (PMTUD) na security list pública; removido o ingress `::/0` indevido das duas security lists; restaurado TCP 22 público (estava ausente); removidos TCP 53 duplicado, UDP 40000/41641/24454/7777, TCP 25565/7777 e ICMP all genérico sem listener no host.
* **Validação:** `curl -6 https://api64.ipify.org` retorna o GUA do omega; `dig @2606:4700:4700::1111` e `ping6` funcionam; NetBird/DNS/HTTPS seguem 200.
* **Evidência:** `hosts/omega/sysctl.nix`; metadata `http://169.254.169.254/opc/v2/vnics/`; OCI security list `Default Security List for darkgui-vps` e security list da sub-rede privada; `ip -6 route`.
* **Pendência operacional:** remover o dynamic group `dg-omega-net-fix` e a policy `omega-net-fix` criados temporariamente para o reparo.

### dns-server não sobe: `crun: open /proc/sys/net/core/rmem_max: Permission denied`

* **Causa:** `net.core.rmem_max`/`wmem_max` não são namespaced o suficiente para o Podman/crun aplicarem via `--sysctl`; o container falha com status 126.
* **Impacto:** `dns-server` entra em `start-limit-hit`; `technitium-provision` e os containers NetBird (`Requires=dns-server.service`) não sobem; HTTPS do Traefik pode responder 504/timeout.
* **Correção:** não declare `net.core.*` no `containerConfig.sysctl`; aplique em `boot.kernel.sysctl` no host (`hosts/omega/sysctl.nix`). `net.ipv4.ip_local_port_range` continua válido no container.
* **Evidência:** `journalctl -u dns-server`; `hosts/omega/services/technitium.nix`; `hosts/omega/sysctl.nix`.

### Waydroid exposto ao host

* **Correção:** firewall da bridge `waydroid0` libera só DNS/DHCP (`53/tcp`, `53/udp`, `67/udp`).
* **Evidência:** `hosts/alfa/services/virtualization.nix`.

### Punktfunk: plugins sem sandbox, tiles de lançadores HM e arte local descartada

* **Causa:** workaround antigo `~/.config/systemd/user/punktfunk-scripting.service.d/20-sandbox.conf` (`PUNKTFUNK_PLUGIN_SANDBOX=off`) de set/2026; o `path` da unit `punktfunk-host` não incluía `/etc/profiles/per-user/gui` (tiles do Heroic/Faugus/Hydra falhavam) e `PUNKTFUNK_LIBRARY_ART_ROOTS` não incluía os ícones do perfil HM.
* **Correção:** override removido (kernel já permite user namespaces e `bwrap` 0.13.1 roda o sandbox); `modules/gaming/punktfunk.nix` adiciona o perfil HM ao `path` da unit e define `PUNKTFUNK_LIBRARY_ART_ROOTS` com home + ícones do sistema/HM + Flatpak. Pastas de biblioteca (`steam:/home/gui/games/steamapps`, `heroic:/home/gui/games`) concedidas via `punktfunk-host plugins grant`.
* **Evidência:** `modules/gaming/punktfunk.nix`; `systemctl --user show punktfunk-scripting`; `journalctl --user -u punktfunk-scripting`.

### Immich sem aceleração / permissão de GPU

* **Correção:** `accelerationDevices = [ "/dev/dri/renderD128" ]` e usuário `immich` nos grupos `video` e `render`.
* **Evidência:** `hosts/alfa/services/immich.nix`.

### NetBird dashboard retorna 502 e entra em `start-limit-hit`

* **Sintoma:** `https://netbird.darkgui.com.br` responde 502; `netbird-dashboard.service` em `failed (start-limit-hit)` com `nginx: [emerg] mkdir() "/var/lib/nginx/tmp/client_body" failed (13: Permission denied)` e `open() "/run/nginx/nginx.pid" failed (13: Permission denied)`.
* **Causa:** o container roda com `dropCapabilities = ["ALL"]` (hardening) e a imagem `netbirdio/dashboard` inicia o `nginx` como root para então descer para o usuário `nginx`; sem `CAP_DAC_OVERRIDE`, o master root não consegue escrever nos diretórios `nginx:nginx` (`/var/lib/nginx`, `/run/nginx`). `CHOWN`/`SETUID`/`SETGID` não cobrem acesso a arquivos de outro dono.
* **Correção:** adicionar `DAC_OVERRIDE` às `addCapabilities` do `netbird-dashboard` em `hosts/omega/services/netbird.nix`; após deploy, `systemctl reset-failed netbird-dashboard.service && systemctl start netbird-dashboard.service`.
* **Evidência:** `journalctl -u netbird-dashboard.service`, `hosts/omega/services/netbird.nix`, teste `podman run --cap-drop ALL ... mkdir /var/lib/nginx/tmp/x` (falha sem `DAC_OVERRIDE`, passa com).

### Beszel: agentes recusam o hub (`Invalid SSH key`) e `LISTEN` ignorado

* **Sintoma:** `alfa` e `omega` cadastrados no hub sem métricas; `journalctl -u beszel-agent` repete `WARN Invalid SSH key addr=100.104.151.223:...` a cada 60s.
* **Causa:** `inventory.beszelKey` não era a chave pública do hub atual (derivável de `/var/lib/private/beszel-hub/beszel_data/id_ed25519` com `ssh-keygen -y`); além disso, `modules/services/monitoring.nix` passava `listen` minúsculo, ignorado pelo agente (lê `LISTEN` via `os.LookupEnv`, case-sensitive), que fazia bind em `*:45876` em vez do endereço configurado.
* **Correção:** `beszelKey` atualizado para a chave do hub; `LISTEN` em maiúsculas em `monitoring.nix`; no hub, sistema `omega` aponta para `127.0.0.1:45876` (`alfa` permanece `100.104.157.198:45876`).
* **Evidência:** `modules/flake/inventory.nix`, `modules/services/monitoring.nix`, `journalctl -u beszel-agent` (Alfa/omega), `ss -ltn | grep 45876`.

---

## Segredos / Sops

### `sops-install-secrets` falha no deploy

* **Causa provável:** chave referenciada em `sops.secrets`/`sops.placeholder` inexistente no YAML do host, ou `defaultSopsFile` ausente.
* **Correção:** conferir **nomes** em `secrets/<host>.yaml` (sem descriptografar) e em `.sops.yaml`; `sops updatekeys` após mudar destinatários. A chave de boot é sempre `/etc/ssh/ssh_host_ed25519_key`.
* **Evidência:** `hosts/{alfa,omega}/sops.nix`, `modules/system/nix.nix`.

### `sops-install-secrets: Error getting data key: 0 successful groups required, got 0`

* **Sintoma:** ativação falha em `setupSecrets`; o log mostra a chave do host importada (`age1ssjz77…`) mas nenhum grupo descriptografa.
* **Causa:** `.sops.yaml` só listava `gui_alfa` (age da chave **do usuário** `~/.ssh/id_ed25519`, usada no `SOPS_AGE_KEY_CMD` interativo). `sops-nix` no boot usa exclusivamente `/etc/ssh/ssh_host_ed25519_key`, que não era destinatário.
* **Correção:** alias `&alfa_host` (`age1ssjz77…`, derivado de `/etc/ssh/ssh_host_ed25519_key.pub`) incluído na regra de `secrets/alfa.yaml` + `sops updatekeys secrets/alfa.yaml`. Conferir com `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`. Não adicione essa chave em `inventory.ageKeys` (é usada pelo backup Restic do `omega`).
* **Evidência:** `.sops.yaml`, `hosts/alfa/sops.nix`.

### `secrets/common.yaml` citado mas inexistente

* **Sintoma:** confusão ao procurar segredos compartilhados.
* **Estado:** `.sops.yaml` tem regra para `secrets/common.yaml` e `AGENTS.md`/`README.md` o mencionam, mas o arquivo **não existe** hoje. Nenhum módulo atual referencia chave `common/...`.
* **Correção:** ver [[04-ROADMAP-E-AUDITORIA]] (decidir criar o arquivo com chaves reais ou remover as menções).

### Rotação de senha do backup quebra Restic e Vaultwarden mirror

* **Causa:** ambos usam `vault_mirror/backup_passphrase`.
* **Correção:** rotacionar juntos (Restic `passwordFile`, `vault-mirror.env`).
* **Evidência:** `hosts/omega/services/restic.nix`, `hosts/omega/services/vaultwarden.nix`.

---

## Build / Deploy

### `deploy --remote-build` falha no `nix copy` com Lix 2.97

* **Sintoma:** `error: path '/nix/store/...-activatable-nixos-system-...' does not exist in the store` durante o build remoto do `omega`.
* **Causa:** o deploy-rs 1.0.0 copia a derivação com `nix copy -s --to ssh-ng://... --derivation drv^out`; o Lix 2.97 rejeita o seletor `^out` nesse comando antes de o build remoto começar.
* **Correção:** `just omega` usa um wrapper temporário de `nix` que remove apenas o sufixo `^out` do `copy --derivation` e chama `deploy --remote-build`; o `nix build` seguinte compila nativamente no `omega`. Não rode `nix build` local do closure `aarch64` (o Alfa cairia no `qemu-aarch64` via binfmt).
* **Evidência:** `justfile` (receita `omega`), `hosts/omega/default.nix` (`remoteBuild = true`); build remoto validado com `nix build '<drv>^out' --eval-store auto --store ssh-ng://nixos@omega`.

### `deploy` sem rollback em falha

* **Correção:** `magicRollback = true` e `autoRollback = true` globais; `interactiveSudo = true` pede senha do `sudo-rs` (só o Alfa, que usa `nh os switch`).
* **Evidência:** `modules/flake/hosts.nix`.

### `deploy /etc/nixos#omega` falha com `sudo: Authentication failed, try again.`

* **Sintoma:** `[deploy] ERROR SSH activation command ... bad exit status: 1`, precedido por `sudo: Authentication failed, try again.` e `sudo: Authentication required but not attempted`; rollback para a geração anterior.
* **Causa:** o `nixos` do omega é `wheel` com `wheelNeedsPassword = true` (sudo-rs 0.2.15) e o deploy-rs injeta a senha via stdin (`sudo -u root -S -p ""`). Senha vazia/errada no prompt — ou conta sem senha em `/etc/shadow` (`mutableUsers = true`) — produz exatamente essas duas mensagens. Reprodução sem deploy-rs: `echo x | sudo -u root -S -p "" true` no omega.
* **Correção:** `nixos` ganhou `NOPASSWD` via `security.sudo-rs.extraRules` (regra depois da do `wheel`, então vence) e `hosts.omega.deploy.interactiveSudo = false`. O Alfa mantém senha. Custo aceito: a chave SSH do `nixos` equivale a root na VPS.
* **Diagnóstico rápido:** `ssh -t nixos@100.104.151.223 sudo -v` — se pedir e aceitar senha, o problema era o input do prompt; se recusar, a senha não existe/está diferente.
* **Evidência:** `hosts/omega/default.nix`, `modules/system/security.nix`.

### Ativação no omega falha com `status 4/NOPERMISSION` e derruba Vaultwarden/Meilisearch

* **Sintoma:** `switch-to-configuration` termina `failed (status 4)`; `nh os switch`/deploy-rs abortam. `vaultwarden` morre com `Address already in use` em `127.0.0.1:8080` e `meilisearch` com `Database version 1.58.0 is higher than the Meilisearch version 1.56.2`.
* **Causa:** o clone `/etc/nixos` do omega estava com histórico **não relacionado** ao `origin/main` (`git pull --ff-only` recusando merge; 384 à frente / 429 atrás) e parado em `c079fd7` (2026-11-27). A ativação usou o estado antigo: `ncro` ainda em `8080` (o fix para `8081` não tinha chegado) e `meilisearch` 1.56 contra um DB já migrado para 1.58 pela geração de 20261124. Unidades que falham agora fazem o `switch-to-configuration` sair com 4.
* **Correção:** `git fetch` + `git reset --hard origin/main` no omega (árvore do HEAD antigo era idêntica à do commit reescrito, sem trabalho local), `systemctl stop ncro` + `start vaultwarden` para socorro imediato e `sudo nixos-rebuild switch --flake /etc/nixos#omega` **localmente** (a primeira ativação ainda precisa de senha: `interactiveSudo = false` já está no repo novo, mas o sudoers antigo só dá NOPASSWD depois de ativar).
* **Lição:** divergência de histórico não pode ficar silenciosa — o timer `nixos-git-sync` só loga o aviso. Depois de reescrever histórico, resetar o clone do omega antes do próximo deploy.
* **Evidência:** `hosts/omega/services/{vaultwarden,karakeep}.nix`, `modules/system/caches.nix`, `modules/system/git-sync.nix`.

### `ncro.service` em loop: `invalid upstream public key … invalid Ed25519 encoding`

* **Sintoma:** `ncro` reinicia a cada 5 s e o proxy do cache fica fora do ar.
* **Causa:** a chave de `zen-browser.cachix.org` em `caches.nix` estava corrompida (`2/Hu8hpvy…`); o Nix só valida a assinatura no uso, então o erro só apareceu no `ncro`.
* **Correção:** usar a chave publicada pelo Cachix (`zen-browser.cachix.org-1:z/QLGrEkiBYF/7zoHX1Hpuv0B26QrmbVBSy9yDD2tSs=` — `https://cachix.org/api/v1/cache/zen-browser`).
* **Evidência:** `modules/system/caches.nix`.

### `ncro.service` em loop: `bind 127.0.0.1:8080 … Address already in use`

* **Sintoma:** `ncro` reinicia a cada 5 s (`Error: bind 127.0.0.1:8080`) e o `switch-to-configuration` aborta com `status 4/NOPERMISSION` (código 4 = alguma unit não subiu, não é permissão).
* **Causa:** a porta padrão 8080 do ncro colide com o `llama-cpp` no Alfa e com o Vaultwarden (`ROCKET_PORT`) no omega.
* **Correção:** `services.ncro.port = 8081` em `caches.nix` (o `server.listen` e o substituter derivam da opção).
* **Evidência:** `modules/system/caches.nix`, `modules/dev/ai/llama-cpp.nix`, `hosts/omega/services/vaultwarden.nix`.

### `zfs-dataset-tuning` falha em host novo

* **Causa:** datasets opcionais (`zpool/var/lib/postgresql`, `zpool/var/lib/llama-cpp`) podem não existir.
* **Correção:** o script já ignora datasets ausentes (`ensure_prop` checa `zfs list`); não crie datasets automaticamente.
* **Evidência:** `hosts/alfa/hardware/storage.nix`.

### `git fetch` no omega falha com `Permission denied (publickey)`

* **Causa:** após a migração para ZFS, `/home/nixos/.ssh` não tinha chave privada (só `known_hosts`), então o `nixos-git-sync` não autenticava no Forgejo.
* **Correção:** chave dedicada do `nixos@omega` guardada em `secrets/omega.yaml` (`git/nixos_ed25519`) e aplicada via `sops.secrets` em `/home/nixos/.ssh/id_ed25519`; host key do Forgejo declarada em `programs.ssh.knownHosts`. A pública precisa estar cadastrada no Forgejo (idealmente como Deploy Key somente leitura do repo).
* **Evidência:** `hosts/omega/sops.nix`, `hosts/omega/default.nix`, `secrets/omega.yaml`.

### CI falha em `shellcheck` ao construir `fastmcp` do `mcp-nixos`

* **Sintoma:** run 219 do `check.yml` falha no passo `Lint shell scripts (shellcheck)`; `nix develop -c shellcheck` compila `python3.14-fastmcp-3.4.7` a partir do source (cache local `127.0.0.1:8081` responde 502) e o teste `tests/server/auth/test_oauth_proxy_storage.py::TestOAuthProxyStorage::test_storage_data_structure` falha com `Left contains 1 more item: {'issuer': None}`.
* **Causa:** `mcp-nixos 3.0.2` fixa `mcp_1 1.30.0` para contornar `mcp` 2.x; a 1.30.0 adicionou o campo `issuer` em `OAuthClientInformationFull` (SEP-2352) e o snapshot do `fastmcp 3.4.7` ainda não o inclui (NixOS/nixpkgs#607352). O `devShell` usa `inputs.nixpkgs.legacyPackages` e não herda o `flake.overlays.default`; sem estender o `pkgs` ali, ele constrói o `mcp-nixos` quebrado do nixpkgs.
* **Correção temporária:** pin `mcp-nixos` (`github:utensils/mcp-nixos`, v3.2.2) com `follows` de `nixpkgs`/`flake-parts` em `.tack/pins.toml`; o overlay dele (`overlays.default`, FastMCP 4 escopado em `mcp-nixos` sem trocar `python3Packages`) entra em `flake.overlays.default` e no devShell. Remover o pin quando o nixpkgs atualizar `mcp-nixos`/`fastmcp`.
* **Evidência:** `.tack/pins.toml`, `.tack/pins.lock.json`, `modules/flake/packages.nix`, `modules/flake/tooling.nix`.

### `nix flake check` falha após bump do `chaotic`/nixpkgs (`datamodel-code-generator`, `sphinx`, `pnpm`)

* **Sintoma:** o workflow `Automated Flake Update` falha em `nix flake check --no-build --all-systems` ao avaliar `hydraJobs.nixos-Alfa`/`nixos-omega`. Em `cdaea04`: `python3.14-datamodel-code-generator-0.71.0` marcado `broken` (via `graphify` → `tree-sitter-config`). Em `08188e7`: `python3.12-sphinx-9.2.0` (`unsupportedPython`, via `linuxtoys` → `python312.withPackages`/`pyopenssl` → `sphinxHook`) e `pnpm-11.27.0` inseguro (`karakeep-0.36.0`, CVE-2026-151531/151532).
* **Correção temporária:** `linuxtoys` removido de `hosts/alfa/default.nix` (módulo mantido em `modules/system/linuxtoys.nix`) e `nixpkgs.config.permittedInsecurePackages = [ "pnpm-11.27.0" ]` em `hosts/omega/services/karakeep.nix`. Reativar/remover quando o nixpkgs atualizar `karakeep` e o `linuxtoys` suportar Python 3.13.
* **Evidência:** `hosts/alfa/default.nix`, `hosts/omega/services/karakeep.nix`, `.tack/pins.lock.json`.

### Build de `llama-cpp-1.2.0` falha ao baixar `shaderc` no FetchContent

* **Sintoma:** `llama-cpp-1.2.0` (e `llama-cpp-vulkan`) aborta em `vk-shaderc` com `error: downloading 'https://codeload.github.com/google/shaderc/tar.gz/b64fd42...' failed` / `Could not resolve host: codeload.github.com` (FetchContent sem rede no sandbox).
* **Causa:** o llama.cpp 1.2.0 passou a compilar shaderc do zero via `FetchContent` (`ggml/src/ggml-vulkan/cmake/shaderc.cmake`); o nixpkgs do pin ainda não fornece as fontes locais, regressão corrigida no master com `GGML_VULKAN_SHADERC_SOURCE_DIR`.
* **Correção temporária:** backport no overlay `flake.overlays.default` (`modules/flake/packages.nix`): `llama-cpp.overrideAttrs` monta `llama-cpp-shaderc-sources` com `shaderc.src` + `glslang.src` + `spirv-tools.src` + `spirv-headers.src` em `third_party/` e passa a feature via `cmakeFlags` (só quando `GGML_VULKAN:BOOL=TRUE`), adicionando `python3` ao `nativeBuildInputs`. Remover quando o nixpkgs/chaotic incorporar o fix.
* **Evidência:** `modules/flake/packages.nix`, `pkgs/by-name/ll/llama-cpp/package.nix` do nixpkgs atual vs. master.

### Build de `proton-vpn-4.22.0` falha no `pythonMetadataCheckPhase`

* **Sintoma:** `nix build` de `proton-vpn-4.22.0` pausa em `Executing pythonMetadataCheckPhase` com `No package metadata was found for proton-vpn` (exit 1).
* **Causa:** o hook compara o `pname` da derivação com o nome da distribuição instalada. O upstream renomeou o projeto para `proton-vpn-gtk-app` (metadados `proton_vpn_gtk_app`), mas o nixpkgs ainda usa `pname = "proton-vpn"` em `pkgs/by-name/pr/proton-vpn/linux.nix`.
* **Correção temporária:** `proton-vpn` removido de `home.packages` em `modules/desktop/core/default.nix` (módulo HM `desktop`). Reativar quando o nixpkgs corrigir o `pname`/metadata check; alternativa pontual é um override com `dontCheckPythonMetadata = true`.
* **Evidência:** log do build `/nix/store/nzv8y92is706zr294v8m0jgr3k5gixas-proton-vpn-4.22.0.drv`, `modules/desktop/core/default.nix`, `.tack/pins.lock.json`.

### Build de `python3.14-semgrep-1.180.0` falha no `pythonRuntimeDepsCheckHook`

* **Sintoma:** `tomli~=2.4.0 not satisfied by version 2.5.0` ao construir `semgrep` pela `home-manager-path` da Alfa.
* **Causa:** o nixpkgs subiu `tomli` para 2.5.0, mas o `semgrep 1.180.0` ainda fixa `tomli~=2.4.0`; `pythonRelaxDeps` do pacote não inclui `tomli` (NixOS/nixpkgs, regressão do bump).
* **Correção temporária:** em `modules/dev/packages.nix`, `semgrep.overridePythonAttrs` adiciona `"tomli"` a `pythonRelaxDeps` (o hook reescreve o `Requires-Dist` do wheel). Remover quando o nixpkgs/semgrep relaxar o pin.
* **Evidência:** `modules/dev/packages.nix`, `.tack/pins.lock.json`.

### `nix eval`/build do punktfunk busca `unom-io/{hermir,omur,usbfs-iso}` sem hash

* **Sintoma:** todo eval/build imprime `warning: No output hash provided for git+https://github.com/unom-io/...` e `fetching git input 'git+https://github.com/unom-io/...'`, atrasando a avaliação.
* **Causa:** o `packaging/nix/packages.nix` do pin `punktfunk` (`crane.vendorCargoDeps`) não tem `outputHashes` para as três deps git do `Cargo.lock` na branch `nix-canary` (rev `b93f5bb`).
* **Mitigação:** o fix upstream está no `main` (`d701e418c`), mas `main` não é publicado no cache (`nix.unom.io` só recebe tags `v*` → `nix-stable` e nightly/dispatch → `nix-canary`). O pin fica em `nix-canary` para aproveitar o cache dos 7 pacotes; trocar para `main`/`e4d0f08` elimina os warnings mas perde o cache e recompila o host.
* **Evidência:** `.tack/pins.toml`, `.tack/pins.lock.json`; `packaging/nix/nixos-module.nix` (`driverLoadsCached`/`layerLoadsCached`); workflow `.gitea/workflows/nix.yml` do punktfunk; `punktfunk-host` de `b93f5bb` responde 200 em `https://nix.unom.io`, o de `e4d0f08` responde 404.
