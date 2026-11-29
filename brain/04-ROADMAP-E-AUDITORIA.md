# 04 · Roadmap e Auditoria

Voltar ao [[00-INDEX]]. Contexto → [[01-ARQUITETURA-E-HOSTS]] · [[02-MODULOS-E-DECISOES]] · [[03-BUGS-E-WORKAROUNDS]].

Última revisão: 2026-11-21 (após adicionar `brain/` e `graphify-nix`).
Marcação: **P0** = risco/segurança · **P1** = dívida relevante · **P2** = melhoria · **P3** = ideia.

---

## P0 — Decisões pendentes com impacto em deploy

| Item | Situação | Ação sugerida |
| :--- | :--- | :--- |
| `secrets/common.yaml` fantasma | `.sops.yaml` tem regra e docs mencionam, arquivo não existe | Criar o arquivo com as chaves realmente compartilhadas (ex.: setup-key NetBird) **ou** remover regra/menções de `AGENTS.md`/`README.md` |
| Harmonia sem chave de assinatura | `signKeyPaths` usa `builtins.pathExists "/var/lib/secrets/harmonia.sec"` | Mover a chave para `sops-nix` e referenciar `config.sops.secrets...path`; só então reativar `cache.enable` |
| Backup das chaves Secure Boot | `pkiBundle = /var/lib/sbctl` fica no ZFS (`/var`) **sem snapshots automáticos** (ADR-023) | Definir cópia offline/criptografada das chaves e documentar restore do Lanzaboote |

## P1 — Dívida técnica / confiabilidade

* **Restore drill de backups:** Restic cobre Vaultwarden, Forgejo, Atuin, Miniflux, Karakeep, NetBird, Technitium e Traefik (`hosts/omega/services/restic.nix`), mas não há registro de teste de restauração. Criar procedimento em `brain/` + checklist trimestral.
* **Immich fora do Restic:** `paths` não inclui `/var/lib/immich` (mídia no Alfa). Como os snapshots automáticos do ZFS foram desligados (ADR-023), definir backup dedicado.
* **CI sem indexação estrutural:** `check.yml` valida formato/lint/flake, mas não detecta notas quebradas em `brain/` nem drift do grafo. Adicionar passo leve:
  - validar que todo wikilink (colchetes duplos) resolve para um arquivo em `brain/`;
  - opcional: `nix run .#graphify-nix` em job noturno e publicar `GRAPH_REPORT.md` como artefato (não bloquear PR).
* **`graphify-nix` sem modo `--check`:** hoje sempre reescreve `graphify-out/`. Um `--check` (gera em tmp e compara contagem de nós/arestas) permitiria uso em CI.
* **Cobertura de alertas:** `backup-failure-notify@` cobre Restic e `podman-auto-update`; falta `OnFailure` em Gatus/Forgejo/technitium-provision.
* **Documentação × código:** ao mudar portas/serviços, atualizar [[01-ARQUITETURA-E-HOSTS]] e o catálogo do `README.md` na mesma mudança.

## P2 — Melhorias planejadas

* **`devShells.default`:** `graphify` e `graphify-nix` já disponíveis; avaliar adicionar `nix-topology` render local (`nix build .#topology.<system>`) e um atalho documentado.
* **Unificar wrappers Python do Graphify:** `~/.local/bin/graphify-python` (Home Manager) e `pkgs/graphify-nix.py` resolvem problemas diferentes; consolidar quando o nixpkgs corrigir o re-exec (ver [[03-BUGS-E-WORKAROUNDS]]).
* **`brain/` no Obsidian:** vault canônico do usuário segue em `~/Documentos/Obsidian Vault` (regra global). Se quiser navegar `brain/` lá, usar link simbólico para a pasta — **não** criar um segundo vault nem versionar `.obsidian/`.
* **Notas geradas:** avaliar gerar `brain/05-MAPA-DE-SERVICOS.md` a partir do grafo (portas/rotas) para evitar divergência manual.
* **`nix-topology` no CI:** publicar SVG/PNG da topologia como artefato do workflow `check.yml`.
* **Testes de avaliação por host:** além de `nix flake check --no-build --all-systems`, rodar `nix-eval-jobs --flake .#hydraJobs` com cache e comparar contagem de derivações entre commits.

## P3 — Ideias / exploração

* Avaliar `impermanence` para `/` no Alfa (hoje não é usado) — exigiria redesenho de datasets e não é prioridade.
* Substituir `nix-index-database` por índice local se o cache remoto ficar instável.
* Métricas de boot (`systemd-analyze`) no Beszel/Gatus para detectar regressões de initrd (`xe` Early KMS, Lanzaboote).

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

- [ ] Toda nota em `brain/` tem link de volta para [[00-INDEX]].
- [ ] Nenhum segredo, chave privada ou valor descriptografado em `brain/`.
- [ ] Grafo reindexado após mudanças em `modules/flake/`, `hosts/` ou `pkgs/`.
- [ ] `graphify-out/` e `.obsidian/workspace*.json` continuam gitignored.
- [ ] `AGENTS.md`, `README.md` e `brain/` concordam sobre hosts, portas e comandos.
