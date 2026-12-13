---
name: writing-plans
description: "Decompoe especificacoes definidas ou features multi-arquivo em plano tecnico atomico e verificavel. Use quando os requisitos ja estiverem claros e a tarefa exigir planejar etapas antes de codar. NÃO use para ideacao vaga (brainstorming), bugs isolados ou ajustes triviais de 1-2 arquivos."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Writing Implementation Plans

Turn an unambiguous spec into an ordered, verifiable execution plan touching the smallest complete set of files.

## Workflow
1. **Locate Touchpoints First:** Use `rg -n` and `ast-grep` to map exact target files, existing helpers to reuse, callers, configs, and test files. Never guess paths or symbol names.
2. **Design Vertical Slices:** Break work into atomic steps (each executable and testable independently). Order dependencies bottom-up (types/schema → core logic → API/UI → integration tests).
3. **Specify Each Step Precisely:**
   - **Files:** Exact paths to create or modify.
   - **Change:** Concrete symbol/behavior change (apply Ponytail YAGNI: reuse repo helpers before inventing new ones).
   - **Verify:** Exact command (`pytest ...`, `npm test -- ...`, `just check`) and expected pass condition.
4. **Risk & Boundary Check:** List affected callers/fixtures, data migration/rollback needs, and explicit stop conditions (`Re-plan if:`) if assumptions break during execution.
5. **Keep Plan Concise:** Omit boilerplate prose and full file dumps. Emit code snippets only for non-obvious interfaces or signatures.
