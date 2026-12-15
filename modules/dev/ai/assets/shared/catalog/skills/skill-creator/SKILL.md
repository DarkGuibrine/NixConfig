---
name: skill-creator
description: "Cria e valida novas Agent Skills no padrao Antigravity 2026 com frontmatter cirurgico e progressive disclosure. Use quando o usuario pedir para criar ou refatorar uma skill. NÃO use para buscar skills prontas na internet (find-skills)."
compatibility: "Antigravity 2.0, Linux/NixOS"
metadata:
  opencode/autoinvoke: false
---

# Skill Creator (Antigravity 2026 Standard)

## Rules
1. **YAML Frontmatter:** `name` (lowercase kebab-case matching folder) + double-quoted `description` (`180–310` chars) with explicit `Use quando...` and `NÃO use para...` boundaries, zero tabs.
2. **Non-Overlapping Scope:** Check existing skills first so triggers never collide.
3. **Progressive Disclosure:** Keep `SKILL.md` concise (`<=120` lines of imperative steps). Move bulky checklists/tables to `./references/` and repeatable CLI checks to `./scripts/` (`--help`).
4. **Verify:** Validate YAML parsing, character limits, and run a 3-prompt positive/negative routing check.
