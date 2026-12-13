---
name: safe-migration-and-upgrade
description: "Conduz upgrades major de frameworks/dependencias, codemods estruturais e migracao/deprecacao gradual de APIs legadas sem regressao. Use quando atualizar versoes com breaking changes ou aposentar codigo/modulo legado. NÃO use para refatoracao simples interna na mesma versao (code-simplifier)."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Safe Migration & Major Upgrade

Upgrade frameworks/dependencies and retire legacy APIs methodically without breaking callers or leaving half-migrated state.

## Protocol
1. **Verify Target Changelog & Migration Guide:**
   - Fetch exact target-version migration docs and breaking changes via MCP `context7` (or official release notes) before editing a single line.
2. **Inventory 100% of Call Sites:**
   - Map all usages of deprecated symbols, config keys, and behavioral changes across the repo using `ast-grep` and `rg -n` (including tests, CI, and scripts).
3. **Execute Expand → Migrate → Verify → Contract:**
   - Upgrade dependencies/lockfile in a clean step.
   - Apply deterministic structural codemods (`ast-grep --rewrite`, official CLI codemods) or thin temporary shims where batching is risky.
   - Update callers/configs systematically in small verifiable batches.
4. **Regression Gate:** Run typecheck, linter, build, and full affected test suite after migration. Remove compatibility shims and dead legacy files only after green verification.
