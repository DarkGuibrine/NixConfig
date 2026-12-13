---
trigger: glob
globs: "*.tsx, *.jsx, *.vue, *.svelte, *.css, *.scss, *.html"
description: "WCAG 2.2 AA baseline, semantic HTML, keyboard focus, and design-token consistency on UI files."
---

# UI & Accessibility Baseline (WCAG 2.2 AA)

- **Semantic HTML First:** Use native `<button>`, `<a href>`, `<nav>`, `<main>`, `<label for>` before reaching for `div` + ARIA roles. Every icon-only button requires an accessible label.
- **Keyboard & Focus:** Keep full keyboard operability (`Tab`, `Enter`, `Escape`) and visible `:focus-visible` outlines. Never remove focus rings without an accessible replacement.
- **Contrast & Tokens:** Ensure `>=4.5:1` text contrast (`>=3:1` large text/UI icons). Reuse existing theme tokens/CSS variables instead of hardcoded colors; support `prefers-reduced-motion`.
- **Complete States:** Handle loading, empty, error, and overflow (`min-w-0`, `truncate` or wrap) explicitly.
