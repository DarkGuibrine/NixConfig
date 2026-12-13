---
name: human-writing
description: "Escreve do zero ou reescreve textos autorais e documentacao (PT-BR e EN) com voz humana natural, trava factual e zero cliches de IA. Use quando redigir ou humanizar READMEs, artigos, posts, docs, e-mails, propostas ou release notes. NÃO use para respostas curtas tecnicas do chat ou edicao de codigo."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Human Writing (Trava Factual + Stop-Slop + Humanizer)

Write or edit human-facing prose in Portuguese (PT-BR) or English with zero AI tells and strict factual fidelity.

## Mandatory Guardrails (Trava Factual)
1. **Never Invent Facts:** Preserve names, numbers, dates, quotes, causal claims, commitments, deadlines, and technical specs verbatim. Never fabricate personal anecdotes, metrics, or examples.
2. **Protect Technical/Normative Text:** Keep code spans, CLI commands, equations, and identifiers exact. Refuse to rewrite legal contracts, medical procedures, or safety-critical manuals creatively.
3. **Preserve Author Stance:** Keep the author's argument, certainty level, and register (do not inject fake informality or hedging).

## Process
1. **Load Language Slop Reference:**
   - PT-BR → read `./references/pt-br-slop.md`.
   - English → read `./references/en-slop.md`.
2. **Draft or Diagnose:** Break uniform AI paragraph cadence; vary sentence length naturally; cut throat-clearing openers and dramatic fragments; start directly with the point.
3. **Stop-Slop Self-Score (Target >= 35/50):**
   Score 1–10 on **Directness, Rhythm, Trust, Authenticity, Density**. If `<35` or any banned cliché/binary contrast (*"Não é X, é Y"* / *"It's not X. It's Y."*) or em-dash crutch remains, revise once cleanly before output.
