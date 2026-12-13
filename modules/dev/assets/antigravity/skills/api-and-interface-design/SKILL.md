---
name: api-and-interface-design
description: "Projeta contratos publicos estaveis (REST, GraphQL, RPC, eventos, CLIs) e fronteiras de tipos entre modulos profundos. Use quando definir endpoints, schemas de payload, versionamento ou interfaces publicas. NÃO use para layout visual/CSS (frontend-design) ou schemas internos de tabelas SQL."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# API & Interface Design

Create deep, narrow, predictable public contracts (REST, RPC, GraphQL, events, CLIs, and module boundaries) that stay stable under change.

## Deep Module & Contract Principles
1. **Simple Interface, Deep Implementation (Ousterhout):** Expose the minimum parameters/methods callers truly need; hide validation, retries, caching, and normalization inside.
2. **Strict Boundary Validation:** Validate and parse untrusted inputs at the boundary into explicit domain types; reject invalid payloads early with deterministic 4xx errors.
3. **Predictable Semantics:**
   - **REST/HTTP:** Consistent plural nouns, proper status codes (`200/201/204`, `400/401/403/404/409/422`, `5xx`), structured error envelope (`code`, `message`, `details`, `requestId`).
   - **Pagination & Filtering:** Default bounded page sizes; explicit cursor/page metadata.
   - **Idempotency:** Support idempotency keys on non-idempotent mutations (payments, job triggers, webhooks).
4. **Evolution Without Breakage:** Prefer additive fields (`optional` responses, tolerant readers) over breaking renames; version or deprecate with clear migration headers/timeline.
5. **Consistency Check:** Match the repository's existing serialization, auth middleware, and OpenAPI/TypedDict/Zod patterns.
