---
name: verification-and-ship
description: "Valida conclusao com evidencia real de build/testes, confere conformidade com a spec e prepara commits convencionais atomicos ou PR via gh. Use quando finalizar tarefas, commitar ou abrir/atualizar PRs. NÃO use para implementacoes ainda em andamento."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Verification & Ship Gate

Never claim work is done, fixed, or passing without fresh verification evidence executed after the final edit.

## 1. Evidence Gate
- Identify the exact verification commands required (tests, typecheck, linter, build, `just check`).
- Delegate noisy builds/test suites (`just check`, full test runners) to `test-verifier` (`model: flash`) and non-trivial pre-commit diffs to `code-reviewer` (`nix-reviewer` in `/etc/nixos`).
- Run them and inspect real output + exit codes **after your last edit**. Never extrapolate from earlier runs or skip failing assertions.

## 2. Spec & Hygiene Check (`spec-to-code-compliance`)
- Inspect `git status -sb` and `git diff --stat`: ensure every requested requirement is satisfied, no stray scratch files/debug logs remain, and zero secrets/`.env` files are staged.

## 3. Atomic Commit & Pull Request (`git` + `gh` CLI)
- **Commits:** Stage scoped files only (`git add <paths>`); never use `--no-verify` or `--amend` pushed history unless asked. Use concise conventional format:
  `<type>(<scope>): <imperative summary>` (e.g., `fix(auth): enforce token expiry <= check`), explaining *why* in body if non-obvious.
- **PRs:** Use `gh pr create` / `gh pr edit` with a factual summary (what changed + why) and a verified **Test Plan** listing actual commands run and results observed.
