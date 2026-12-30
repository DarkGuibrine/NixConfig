# 04 · Roadmap e Auditoria

Voltar ao [[00-INDEX]]. Contexto → [[01-ARQUITETURA-E-HOSTS]] · [[02-MODULOS-E-DECISOES]] · [[03-BUGS-E-WORKAROUNDS]].

Última revisão: 2026-12-27 (reformulação geral da infra: poda de inputs/meta-infra, consolidação Dendritic, hardening do `omega`, backup `sbctl`, limpeza de tuning do `Alfa`).
Marcação: **P0** = risco/segurança · **P1** = dívida relevante · **P2** = melhoria · **P3** = ideia.

---

## P0 — Decisões pendentes com impacto em deploy (ações manuais de `sops`)

| Item | Situação | Ação sugerida |
| :--- | :--- | :--- |
| `miniflux/admin_password` | `hosts/omega/services/miniflux.nix` ainda usa `technitium/admin_password` como placeholder | Cadastrar `miniflux/admin_password` via `sops secrets/omega.yaml` e atualizar a referência |
| Passphrase separada `vault-mirror` | `vault-mirror:latest` ainda compartilha `vault_mirror/backup_passphrase` com o Restic | Criar chave própria em `secrets/omega.yaml` e desacoplar do Restic |
| Chave age `key3` sem dono | Destinatária de todos os `secrets/*.yaml` e de `inventory.ageKeys`; `inventory.ageKeys` também não lista `alfa_host` | Identificar ou revogar (`sops updatekeys`) e unificar a lista com `.sops.yaml` |

*(Fechado em 2026-12-27: backup semanal cifrado de `/var/lib/sbctl` via `sbctl-backup.timer` em `/var/backups/sbctl-keys.tar.gz.age`; `forgejo-runner` sem socket rootful do Podman; `karakeep` com `DISABLE_SIGNUPS=true` e `HOSTNAME=127.0.0.1`; `rclone.conf` isolado de `vaultwarden`/`forgejo`; `services.netbird.clients.default` com `hardened = true` e `/var/lib/netbird-client` no `omega`; `darkgui-site` migrado para systemd nativo; `dnsDelegates` configurado no `omega`.)*

## P1 — Dívida técnica / confiabilidade

* **Restore drill de backups:** Restic cobre Vaultwarden, Forgejo, Atuin, Miniflux, Karakeep, NetBird, Technitium, Traefik e OxiCloud (`/var/lib/oxicloud` + dump do PostgreSQL; `hosts/omega/services/restic.nix`), com UI Web **Backrest** (`https://backups.darkgui.com.br`, login admin) para inspeção/restore e repositório `proton-backups` declarado em config externa. Primeiro drill em **2026-12-25**: restaurado `/var/backup/miniflux/miniflux.sql` do snapshot `91e47471` para `/var/lib/backrest/restores` via API do Backrest (operação 14, sucesso; sha256 `7744f9bc…` idêntico ao original; cópia temporária removida). Repetir trimestralmente.
* **Immich desativado:** `hosts/alfa/services/immich.nix` está com `enable = false`. Se reativar no futuro, incluir `/var/lib/immich` em uma rotina dedicada de backup (ADR-023).
* **CI sem indexação estrutural:** `check.yml` valida formato/lint/flake + links do `ai/brain/`, mas não verifica drift do grafo. Opcional: `nix run .#graphify-nix` em job noturno e publicar `GRAPH_REPORT.md` como artefato.
* **`graphify-nix` sem modo `--check`:** hoje sempre reescreve `graphify-out/`. Um `--check` (gera em tmp e compara contagem de nós/arestas) permitiria uso em CI.
* **Containers em `:latest` + auto-update:** política atual no omega (`AutoUpdate=registry`, 04:00) e no open-webui do Alfa (`docker-update-open-webui.timer`); healthchecks adicionados em `dns-server`, `netbird-server` e `netbird-dashboard`; `OnFailure` nos quadlets; alertas de frescor dos backups no Grafana (`backup_last_success_timestamp_seconds`) + watchdog externo no Alfa. Restore drill inicial validado pelo Backrest.
* **Criptografia em repouso no omega:** avaliar ZFS encryption por dataset (ex.: dados do Vaultwarden/OxiCloud) com desbloqueio via sops; exige recriar datasets e testar o boot, por isso não foi aplicado agora.
* **Experiência de recuperação:** runbook em [[05-RUNBOOK-RECUPERACAO]]; chaves de host e `rclone.conf` agora vão criptografados ao Proton/Dropbox (`host-secrets-backup`), mas backup offline de `/var/lib/sbctl` e das chaves age administradoras segue manual.
* **Partes fora do Nix:** binário do `ai-memory` em `~/.local/bin` não é reprodutível; empacotar em `pkgs/` quando estabilizar.
* **Chaotic-Nyx:** o repo foi arquivado em dez/2025 e voltou depois; `nixpkgs` segue `chaotic/nixpkgs`. Decisão atual: manter. Alternativa para o kernel, se precisar: `xddxdd/nix-cachyos-kernel`.
* **Documentação × código:** ao mudar portas/serviços, atualizar `hosts/omega/services/_catalog.nix`, [[01-ARQUITETURA-E-HOSTS]] e o catálogo do `README.md` na mesma mudança.
* **NetBird peer auth (v1.0.0+):** `server.peerAuth` ainda não existe na 0.86.1; quando a v1.0.0 estiver disponível em servidor e todos os clientes, adicionar `server.peerAuth.signingKeyFile` em `/var/lib/netbird/peer_auth_signing.pem`, `hostnames = [ "netbird.darkgui.com.br" ]`, `checkTime = true` e só depois `required = true` removendo `server.authSecret`/`NB_AUTH_SECRET`. A chave fica no volume de dados e entra no backup.
* **NetBird pós-MVP (opcional):** persistir sessões OAuth do MCP em Redis (`NB_CACHE_REDIS_ADDRESS`) se os restarts diários do auto-update incomodarem; avaliar CrowdSec AppSec/plugin no Traefik e restringir dashboard/API por `wt0-only` (pode bloquear admin sem NetBird); manter PostgreSQL de fora enquanto houver uma única instância (SQLite é o recomendado para single-node).

## P2 — Melhorias planejadas

* **Release checks:** o `stylix` já acompanha 27.05 e voltou a validar o release (default `enableReleaseChecks`); só `aagl.enableNixpkgsReleaseBranchCheck` segue desligado porque o upstream ainda é 26.11; reativar quando subir.
* **ncro:** `cache.mass_query` subiu para 160/24; se ainda houver timeout de narinfo no `just check`, medir de novo (rajada de 200 misses) antes de mexer em `http-connections`.
* **`devShells.default`:** `graphify` e `graphify-nix` já disponíveis; avaliar adicionar `nix-topology` render local (`nix build .#topology.<system>`) e um atalho documentado.
* **Unificar wrappers Python do Graphify:** `~/.local/bin/graphify-python` (Home Manager) e `ai/graphify-nix.py` resolvem problemas diferentes; consolidar quando o nixpkgs corrigir o re-exec (ver [[03-BUGS-E-WORKAROUNDS]]).
* **`ai/brain/` no Obsidian:** vault canônico do usuário segue em `~/Documentos/Obsidian Vault` (regra global). Se quiser navegar `ai/brain/` lá, usar link simbólico para a pasta — **não** criar um segundo vault nem versionar `.obsidian/`.
* **Notas geradas:** avaliar gerar `ai/brain/05-MAPA-DE-SERVICOS.md` a partir do grafo (portas/rotas) para evitar divergência manual.
* **`nix-topology` no CI:** publicar SVG/PNG da topologia como artefato do workflow `check.yml`.
* **Testes de avaliação por host:** além de `nix flake check --no-build --all-systems`, rodar `nix-eval-jobs --flake .#hydraJobs` com cache e comparar contagem de derivações entre commits.

## P3 — Ideias / exploração

* Avaliar `impermanence` para `/` no Alfa (hoje não é usado) — exigiria redesenho de datasets e não é prioridade.
* Substituir `nix-index-database` por índice local se o cache remoto ficar instável.
* Métricas de boot (`systemd-analyze`) no Beszel/Gatus para detectar regressões de initrd (`xe` Early KMS, assinatura `sbctl`).

---

## Auditoria rápida (checklist executável)

```bash
# 1. Estrutura e memória
git status -s
nix run .#graphify-nix                  # reconstrói grafo + relatório
graphify query "quais módulos usam option:inventory.netbirdIps"

# 2. Formatação e lint
nix fmt
nix develop -c statix check .
nix develop -c deadnix --fail .

# 3. Avaliação pura (sem build pesado)
nix flake check --no-build --all-systems

# 4. Plano de build dos hosts
nix build .#nixosConfigurations.Alfa.config.system.build.toplevel --dry-run --no-link
nix build .#nixosConfigurations.omega.config.system.build.toplevel --dry-run --no-link
```

Critérios de aceite para considerar a memória “saudável”:

- [ ] Toda nota em `ai/brain/` tem link de volta para [[00-INDEX]].
- [ ] Nenhum segredo, chave privada ou valor descriptografado em `ai/brain/`.
- [ ] Grafo reindexado após mudanças em `modules/flake/`, `hosts/` ou `pkgs/`.
- [ ] `graphify-out/` e `.obsidian/workspace*.json` continuam gitignored.
- [ ] `AGENTS.md`, `README.md` e `ai/brain/` concordam sobre hosts, portas e comandos.

---

## Technitium: tentativa nativa revertida (ADR-028)

O serviço nativo foi implementado e revertido em `2ec0d1f`. Fica registrado
para quem quiser tentar de novo:

1. `chown -R technitium:technitium /var/lib/technitium /var/log/technitium`;
2. decidir se o endereço continua `.53` (exigiria adicionar o IP na interface
   da bridge, que tem nome dinâmico) ou migrar consumidores para `.1`;
3. lembrar que a rota DoH do Traefik usa a porta web do serviço (`:5380`), não `:80`.

Pendências que seguem abertas: cadastrar `miniflux/admin_password` no sops, identificar/revogar a chave age `key3` e backup de `/var/lib/sbctl`.
