---
name: frontend-design
description: "Cria e remodela interfaces web/UI com direcao estetica autoral, cores OKLCH, ritmo tipografico e acessibilidade WCAG AA. Use quando construir paginas, dashboards, componentes visuais ou melhorar UX/design. NÃO use para logica pura de backend, APIs sem tela ou scripts CLI."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Frontend Design & Craft

Build distinctive, responsive, accessible interfaces with clear visual hierarchy and zero generic "AI template slop".

## Workflow
1. **Set Aesthetic Direction First:** Before writing JSX/CSS, choose a deliberate visual identity grounded in the product's domain (density, typography pairing, surface hierarchy, accent restraint).
2. **Color & Surface System:**
   - Reuse existing project design tokens/theme variables first.
   - When creating a palette, use perceptually uniform scales (OKLCH/HSL), one dominant surface neutral, clear borders/elevation, and one purposeful accent. Maintain `>=4.5:1` text contrast (`>=3:1` UI/large text).
3. **Typography & Spatial Rhythm:**
   - Establish crisp size/weight hierarchy; use `tabular-nums` for metrics, tables, and counters; prevent overflow (`min-w-0`, wrapping, truncation with tooltips/titles).
4. **Complete Interactive States & A11y (WCAG 2.2 AA):**
   - Build all states: default, hover, `:focus-visible`, active, disabled, loading, empty, and actionable error.
   - Semantic HTML first (`<button>`, `<nav>`, `<main>`, `<label>`); full keyboard navigation; respect `prefers-reduced-motion`.
5. **Anti-Slop Audit:** Before finishing, inspect `./references/impeccable-anti-slop.md` and run a `distill` + `polish` pass (remove decorative clutter, redundant wrappers, and clichés).
