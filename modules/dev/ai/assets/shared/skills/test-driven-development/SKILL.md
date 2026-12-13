---
name: test-driven-development
description: "Conduz implementacao de features e logica de negocio pelo ciclo estrito Red-Green-Refactor. Use quando criar funcionalidade nova com regras de negocio, parsers, calculos ou suites de testes. NÃO use para ajustes puramente visuais, docs, prototipos descartaveis ou investigacao inicial de bug."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Test-Driven Development (Red-Green-Refactor)

Drive new behavior and critical business logic through failing tests first so every line of code is proven necessary.

## Strict Cycle
1. **RED — Write One Minimal Failing Test:**
   - Test observable public behavior and edge cases (`empty`, `zero`, `null`, boundaries, error paths), not private implementation details.
   - Avoid excessive mocking; mock only external I/O or non-deterministic boundaries.
   - **Run the test and verify it fails** for the expected missing behavior (not a syntax/import typo).
2. **GREEN — Minimum Code to Pass:**
   - Write the simplest complete implementation that turns the test green (apply YAGNI; no speculative flags or abstractions).
   - Run the test suite and confirm pass.
3. **REFACTOR — Clean Without Changing Behavior:**
   - Remove duplication introduced in RED/GREEN, clarify naming, and keep helpers cohesive.
   - Re-run tests after refactoring; all must remain green.

## Guardrails
- Never delete or weaken an assertion to make a broken test pass.
- Do not write multiple speculative tests before making the first one pass.
