---
name: ponytail-audit
description: "Audita um repositorio ou pacote inteiro em modo somente-leitura procurando bloat, codigo morto, dependencias descartaveis, riscos sob carga e divida shortcut. Use quando auditar saude geral do repo ou descobrir o que deletar. NÃO use para revisar apenas o diff atual (code-review-and-quality)."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Ponytail Repo Audit & Debt Ledger (Read-Only)

Audit an entire codebase or package like a senior engineer inheriting on-call ownership. **Read-only report; modify zero files.**

## 1. Map the System First
- Inspect README, build/deploy configs, dependency manifest, entrypoints, tests, and recent hot files (`git log -n 20 --stat`).
- State the assumed production load/concurrency explicitly.
- Trace critical paths end-to-end: user input, auth, money/state writes, background jobs, shared state.

## 2. Hunt Findings (Priority Order)
1. **Bugs & Contract Drift:** Disagreeing callers/callees, divergent duplicate rules, missing boundary checks.
2. **Security & Data Loss Risks:** Injection, exposed secrets, non-atomic writes, swallowed errors.
3. **Scale Hazards:** Unbounded queues/caches, per-item queries (N+1), check-then-write races.
4. **Risky Untested Paths:** Critical branches/parsers/auth without tests.
5. **Bloat & Deletable Code (`Lean`):** Dead modules (verify with `rg` across tests/configs/dynamic strings before flagging), dependencies replaceable by stdlib/few lines, single-impl interfaces, near-duplicate helpers.
6. **Debt Ledger:** List every `shortcut:` / `TODO` / `FIXME` comment with its stated limit and whether current load approaches it.

## 3. Report Format
- `What this repo does:` + `Assumed load:` (2–3 lines).
- Max 20 numbered findings grouped (`Must fix`, `Should fix`, `Nice to have`) with concrete case, `path:line`, and smallest fix (preferring deletions).
- End with `Verdict:`, `Lean: -N lines, -M deps possible.`, and `Not checked:`.
