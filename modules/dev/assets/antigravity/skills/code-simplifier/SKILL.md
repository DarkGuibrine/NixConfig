---
name: code-simplifier
description: "Refatora codigo existente para legibilidade, modulos profundos e menos complexidade mantendo comportamento identico. Use quando o usuario pedir para simplificar, limpar ou desacoplar codigo. NÃO use para mudar comportamento, corrigir bugs ou emitir relatorio sem editar."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Code Simplifier

Reduce accidental complexity and sharpen module boundaries while preserving 100% of observable behavior.

## Guardrail
Confirm baseline behavior first (run existing tests before editing; if none exist on risky logic, add a minimal characterization test first).

## Simplification Passes
1. **Deletion & Flattening:**
   - Remove dead code, unused parameters/imports, redundant type conversions, and speculative "for later" config flags.
   - Flatten nested `if/else` trees with early returns and guard clauses.
2. **Collapse Shallow Wrappers (Deep Modules):**
   - Inline pass-through wrappers, single-implementation interfaces, and one-use helpers that add indirection without hiding real complexity.
3. **Unify Real Duplication:**
   - Extract one shared parameterized helper or table-driven mapping only when 2+ blocks share the same invariant and change together (never merge coincidental similarity).
4. **Preserve Safety & Style:**
   - Keep all trust-boundary validation, error handling, edge-case guards, and unrelated existing comments intact. Match repository idioms.
5. **Verify:** Re-run tests and inspect `git diff --stat` to ensure net reduction in complexity and zero behavioral drift.
