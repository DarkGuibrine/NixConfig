---
name: nextjs-cache-and-app-router
description: "Configura Next.js App Router, diretivas use cache, Route Handlers, Server Actions seguros e streaming Suspense. Use quando desenvolver rotas, caching ou mutacoes no Next.js. NÃO use para bibliotecas React sem Next.js."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Next.js App Router & Cache Architecture

## Rules
1. **Verify Version Semantics:** Query MCP `context7` for the project's exact Next.js version (`use cache`, `revalidateTag`, dynamic IO defaults changed across 15/16).
2. **Streaming & Boundaries:** Wrap async dynamic sections in `<Suspense>` with lightweight fallbacks so static shells stream immediately.
3. **Server Actions Security:** Treat every Server Action as a public HTTP POST endpoint: authenticate user, authorize ownership, and validate inputs with Zod/schema before mutating DB.
4. **Route Handlers:** Never leak internal errors; return explicit status codes and `Cache-Control` headers.
