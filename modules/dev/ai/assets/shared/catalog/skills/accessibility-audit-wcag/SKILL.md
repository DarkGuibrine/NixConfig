---
name: accessibility-audit-wcag
description: "Conduz auditoria completa WCAG 2.2 AA cobrindo navegacao por teclado, leitores de tela, ARIA, contraste e formularios. Use quando auditar conformidade a11y dedicada. NÃO use para desenho visual inicial (frontend-design)."
compatibility: "Antigravity 2.0, Linux/NixOS"
metadata:
  opencode/autoinvoke: false
---

# Accessibility Audit (WCAG 2.2 AA)

## Checklist
1. **Keyboard Navigation:** Tab order matches visual flow; zero keyboard traps; modals trap focus cleanly and restore focus on close (`Escape` closes).
2. **Semantics & Landmarks:** Single logical `<h1>`, `<main>`, `<nav>`, `<header>`; all form controls paired with `<label>` and `aria-describedby` for errors.
3. **ARIA Restraint:** Verify `aria-expanded`, `aria-controls`, `aria-live="polite"` on dynamic updates; fix broken ARIA roles before adding new ones.
4. **Contrast & Target Size:** `>=4.5:1` normal text, `>=3:1` UI graphics/focus rings; interactive targets `>=24x24px`; test at 200% zoom and `prefers-reduced-motion`.
