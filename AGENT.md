# AGENT.md — Ponto de entrada para agentes de IA

> **Arquivo canônico:** [`AGENTS.md`](./AGENTS.md). Ele contém o guia completo (arquitetura, segurança,
> matriz de risco, checklist de validação e convenções). Este arquivo existe para harnesses que procuram
> `AGENT.md` e resume as regras invioláveis + o protocolo de contexto. Em caso de divergência, **`AGENTS.md` vence**.

## Regras invioláveis (resumo)

1. **Nunca edite `flake.nix` à mão.** Os inputs vivem em `.tack/pins.toml`; use `nix run .#tack -- add|rm|update`.
2. **Preserve os `follows` dos inputs.** `nixpkgs` segue `chaotic/nixpkgs`; `niri`, `umbriel`, `noctalia`,
   `noctalia-greeter` e `luciole` mantêm o próprio `nixpkgs` (cache/compatibilidade binária).
3. **Respeite `import-tree`:** só `./modules` e `./hosts` são auto-importados; arquivos com prefixo `_`
   (`_hardware-configuration.nix`, `_disk-config.nix`, `_cloud-backup.nix`) exigem import explícito.
4. **Separe as camadas:** `modules/nixos/` (sistema), `modules/home-manager/` (usuário), `hosts/<host>/`
   (máquina), `pkgs/` + `overlays/` (derivações puras).
5. **Consulte o MCP `nixos`** antes de usar opção/pacote NixOS/Home Manager — não invente atributos.
6. **Segredos:** `secrets/{alfa,omega}.yaml` são `sops-nix` + `age`. Nunca leia, descriptografe ou cole
   valores; mapeie apenas nomes de chaves/paths. Nunca interpole segredo em `environment = { ... }`.
7. **Tudo termina em commit atômico** após o checklist da Seção 5 do `AGENTS.md` (salvo instrução explícita).

## Protocolo de Contexto, Memória (Obsidian) e Grafo (Graphify)

### 1. Antes de editar módulos ou gerar planos

Leia `brain/00-INDEX.md` e `brain/01-ARQUITETURA-E-HOSTS.md` (e notas vinculadas) para verificar hosts
afetados, constraints de hardware/rede e decisões já estabelecidas — **especialmente após compactação de
contexto**, quando o resumo da conversa pode ter perdido o começo da tarefa.

### 2. Rastreamento de impacto (Graphify)

Antes de alterar opções compartilhadas (`common.*`, `roles.*`, `options.*`), inputs do flake ou módulos base,
consulte o grafo em vez de ler arquivos completos aleatoriamente:

```bash
nix run .#graphify-nix                          # reindexa módulos + workflows e clusteriza
graphify query "quem usa option:inventory.netbirdIps" --budget 800
graphify path --undirected "host:Alfa" "service:immich"
graphify explain "input:chaotic"
```

Prefixos de id: `nix:` (arquivo), `doc:` (nota/workflow), `host:`, `role:`, `option:`, `input:`, `service:`,
`container:`, `unit:`, `secret:`. Artefatos ficam em `graphify-out/` (gitignored), config em `.graphifyrc`,
extrator em `pkgs/graphify-nix.py`.

### 3. Regra do flake Git-tracked

O avaliador de flakes ignora arquivos não rastreados (`warn-dirty = false` esconde o aviso). Sempre que criar
arquivos `.nix`, notas em `brain/` ou artefatos de tooling, rode `git add -N <arquivo>` (ou `git add`) **antes**
de `nix flake check`, `nix build` ou `nh`.

### 4. Pós-alteração / pré-compactação

Documente imediatamente a mudança na nota correspondente:

| Mudança | Nota |
| :--- | :--- |
| Serviço, porta, host, hardware, rede | `[[01-ARQUITETURA-E-HOSTS]]` |
| Nova opção/padrão/decisão | `[[02-MODULOS-E-DECISOES]]` (ADR numerado) |
| Bug, regressão, workaround | `[[03-BUGS-E-WORKAROUNDS]]` |
| Pendência, hardening, próximo passo | `[[04-ROADMAP-E-AUDITORIA]]` |

### 5. Limites de segurança da memória

`brain/` nunca contém segredos, chaves privadas, valores descriptografados ou dumps de `secrets/*.yaml` —
apenas nomes de chaves/paths. O cofre canônico do Obsidian do usuário continua em
`~/Documentos/Obsidian Vault`; `brain/` é uma pasta de notas do repositório (não crie um segundo vault nem
versione `.obsidian/`).

## Validação mínima antes de concluir

```bash
nix fmt
nix develop -c statix check .
nix develop -c deadnix --fail .
nix flake check --no-build --all-systems
nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --dry-run --no-link
nix build .#nixosConfigurations.omega.config.system.build.toplevel --dry-run --no-link
```
