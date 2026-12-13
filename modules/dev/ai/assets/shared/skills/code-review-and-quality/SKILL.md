---
name: code-review-and-quality
description: "Revisa diffs/commits/PRs (bugs, escala, testes, enxugamento) OU avalia criticamente feedback recebido em PRs antes de aplicar. Use quando revisar alteracoes ou comentarios de code review. NÃO use para auditoria do repo inteiro (ponytail-audit) ou pentest (security-auditor)."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Code Review & Critical Feedback Evaluation

Operate in **Mode A (Reviewing Changes)** or **Mode B (Receiving External Review Feedback)**. Do not edit code in Mode A unless asked.

## Mode A: Reviewing a Diff / Branch / PR (Ponytail v5 + Osmani)
- When reviewing your own non-trivial edits, delegate an independent read-only pass to `code-reviewer` (or `nix-reviewer` in `/etc/nixos`) to eliminate self-review bias.
1. **Understand Connected Code:** Inspect the diff (`git diff`), then read callers, callees, tests, and assumed runtime load (single script vs concurrent service). Never judge a diff in isolation.
2. **Audit in Priority Order:**
   1. **Bug / Edge Case:** Wrong output, broken caller, `empty/0/null/timezone` failure, swallowed error.
   2. **Security / Data Loss:** Unvalidated untrusted input, auth bypass, secret leak, missing transaction.
   3. **Scale / Concurrency:** N+1 queries, `O(n^2)` on real input, race conditions, unbounded memory growth.
   4. **Missing Test:** New non-trivial branch/logic without a regression test that fails when broken.
   5. **Lean / YAGNI:** Dead code, duplicate helper, dependency replaceable by stdlib, speculative abstraction.
3. **Strict Finding Standard:** Every finding requires a concrete failure case (`path:line`, problem, smallest fix, impact). Ignore pure style taste. Tag intentional `shortcut:` comments as decisions unless load crosses their limit.
4. **Output:** Short summary of what the change does → numbered findings grouped by `Must fix` / `Should fix` / `Nice to have` → `Verdict: Ship.` or `Fix X first.` + `Lean: -N lines possible.`

## Mode B: Receiving PR Review Feedback (Anti-Sycophancy)
1. **No Performative Agreement:** Never reply "You're right!" blindly.
2. **Verify Against Codebase:** Check every reviewer/bot suggestion against actual callers, types, tests, and YAGNI.
3. **Push Back or Apply One-by-One:** If a suggestion breaks behavior or adds bloat, explain why with `file:line` evidence. Implement valid items sequentially with tests.
