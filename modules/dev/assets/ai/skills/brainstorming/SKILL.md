---
name: brainstorming
description: "Refina ideias abertas e requisitos ambiguos via entrevista em arvore de decisao (grill-me) antes de planejar ou codar. Use quando o escopo estiver vago, aberto ou o usuario pedir para questionar/estressar uma ideia. NÃO use para bugs, escopos ja fechados ou edicoes diretas."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Brainstorming & Decision Grilling

Eliminate ambiguity before writing plans or code. Surface hidden assumptions and walk the user through a decision tree.

## Rules
1. **Verify Repo Facts Yourself:** Never ask the user what files, tools, `rg`, or `read_file` can answer. Inspect the codebase first (or dispatch `research` subagent for broad scans).
2. **Map the Decision Tree:** Identify every open branch where choices cascade. Compute the **frontier** (questions whose prerequisites are already settled).
3. **Grill in Focused Rounds:**
   - Present all frontier questions together, numbered (`Q1`, `Q2`, ...).
   - Provide one `➡️ Recomendação:` per question, phrased so **"sim"** accepts the recommendation.
   - Defer downstream questions whose answers depend on an open branch.
4. **Explore Approaches:** Once key branches settle, propose 2–3 concrete architectural options with trade-offs (complexity, YAGNI fit, risk) and state the recommended simplest path.
5. **Lock Spec Before Exit:** Output a compact specification summary (Goal, Non-Goals, Constraints, Acceptance Criteria) ready for `writing-plans` or implementation. Wait for user confirmation before mutating project code.

## Anti-Patterns
- Do not write speculative implementation code during brainstorming.
- Do not ask generic filler questions ("what tech stack?") when `package.json`/`flake.nix`/`pyproject.toml` already exists.
- Do not propose over-engineered abstractions when a direct module or stdlib call solves the core need.
