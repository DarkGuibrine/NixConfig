---
name: domain-modeling
description: "Extrai linguagem ubiqua, fronteiras de contexto DDD, GLOSSARY.md e ADRs curtos para dominios de negocio complexos. Use quando alinhar terminologia e regras de dominio do projeto. NÃO use para modelagem fisica SQL (database-and-sql)."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Domain Modeling & Ubiquitous Language

## Workflow
1. **Detect Term Drift:** Scan code and docs for synonyms meaning different things (e.g., `account` vs `tenant` vs `workspace`) or overloaded names.
2. **Establish Canonical Terms:** Propose a single unambiguous term per concept, explicitly listing banned synonyms.
3. **Document Concisely:** Maintain a compact `GLOSSARY.md` and numbered ADRs (`Context → Decision → Consequences`) rather than sprawling prose.
4. **Reflect in Code:** Align module boundaries, types, and API names with the agreed domain vocabulary.
