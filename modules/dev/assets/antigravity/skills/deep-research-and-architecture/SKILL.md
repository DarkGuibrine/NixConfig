---
name: deep-research-and-architecture
description: "Executa pesquisa tecnica com fontes primarias, extracao limpa de URLs e mapeamento/diagramacao arquitetural de sistemas. Use quando pesquisar protocolos/benchmarks, explicar arquitetura de um repo ou gerar diagramas Mermaid/visuais. NÃO use para lookup rapido de 1 lib (use context7) ou brainstorming."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Deep Research & Architecture Mapping

Produce verified, primary-source research and clear structural maps of complex codebases.

## Part A: External Technical Research
1. **Primary Sources First:** Prefer official docs, RFCs, GitHub source/releases, and reproducible benchmarks over blog summaries. Cite real URLs inspected.
2. **Clean Extraction (Token Hygiene):**
   - Check for `llms.txt` or `.md` doc mirrors (e.g., `<url>.md`) before fetching raw HTML.
   - For standard HTML pages, extract clean Markdown via `npx -y defuddle parse "<url>" --md` (fallback to `search_web` if blocked).
3. **Separate Evidence from Inference:** Quote exact limits, versions, and numbers observed; flag anything inferred explicitly.

## Part B: Codebase Architecture & Diagrams
1. **Trace Real Entrypoints:** Map bootstrap files, module boundaries, data/auth flows, and storage via `rg -n` / `ast-grep` rather than guessing from folder names.
2. **Mermaid Best Practices:** Use `flowchart LR/TD`, `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, or `erDiagram`. Always quote node labels containing parentheses/brackets (`id["Worker (Pool)"]`), and avoid HTML tags inside labels.
3. **Interactive Visuals:** When rich interactive diagrams, charts, or UI walkthroughs add real clarity, invoke the built-in `generative_ui` workflow (`<agent-embed>`) using Antigravity's CSP-allowlisted Tailwind and semantic CSS theme variables.
