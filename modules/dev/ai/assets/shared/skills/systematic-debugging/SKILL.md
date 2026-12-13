---
name: systematic-debugging
description: "Isola cientificamente a causa-raiz de bugs, falhas de teste, stack traces e regressoes antes de qualquer correcao. Use quando algo estiver quebrando, falhando no build/CI ou apresentando comportamento incorreto. NÃO use para otimizar codigo lento que ja funciona (performance-optimization) ou criar features."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Systematic Debugging

**Iron Law:** Never propose or apply a fix before isolating and confirming the root cause. Symptom patches create recurring bugs.

## 4-Phase Protocol
1. **Reproduce & Observe:**
   - Capture the exact failing command, stack trace, exit code, and minimal reproduction input.
   - Delegate long stack traces, container/CI logs, and broad caller tracing to `bug-triager` (`model: flash`).
   - Read the full error and recent `git diff` / `git log -n 5` if a regression just appeared.
2. **Trace & Map Callers:**
   - Trace the failing value backward from crash site to origin across module/trust boundaries.
   - `rg -n` **every caller** of the suspect function to see if the bug lives in shared logic or a single call site.
3. **Single-Hypothesis Testing:**
   - Formulate one falsifiable hypothesis at a time. Inspect state or add a temporary targeted probe/test.
   - **Circuit Breaker:** If 2 consecutive fix attempts fail, stop patching! Question the underlying architectural assumption and report what failed.
4. **Regression Test + Shared Fix:**
   - Write a minimal failing test reproducing the exact bug first.
   - Fix the root cause once in the shared path (preserve error handling and edge cases).
   - Re-run the reproduction test and adjacent suite to verify green output.
