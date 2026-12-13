---
name: vercel-react-best-practices
description: "Otimiza componentes React 19, eliminando waterfalls, re-renders e acoplamento entre Server e Client Components. Use quando trabalhar em apps React modernos com foco em composicao e performance. NÃO use para CSS/design visual puro (frontend-design)."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Vercel React Best Practices

## Rules
1. **Eliminate Request Waterfalls:** Fetch independent data in parallel (`Promise.all`) or lift fetches to Server Components / route loaders instead of cascading `useEffect` chains.
2. **Server/Client Boundaries:** Keep data fetching, secrets, and heavy dependencies on the server; add `"use client"` only at leaf interactive components.
3. **Composition Over Prop Drilling:** Prefer `children` and slot props over boolean prop explosion; avoid `useEffect` for derived state (compute during render).
4. **Bundle & Render Hygiene:** Lazy-load heavy client-only widgets (`dynamic`/React.lazy); memoize only measured expensive subtrees (React Compiler handles routine cases).
