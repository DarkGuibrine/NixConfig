---
name: mcp-builder
description: "Projeta e implementa servidores MCP enxutos em TypeScript ou Python FastMCP com poucos tools coesos e schemas economicos. Use quando criar servidores MCP novos. NÃO use para configurar servidores ja prontos em mcp_config.json."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# MCP Server Builder

## Design Rules
1. **Minimize Tool Surface:** Expose 2–6 high-level, workflow-oriented tools instead of 30 raw 1:1 REST endpoint wrappers (saves thousands of schema tokens).
2. **Concise Descriptions & Strict Schemas:** Keep descriptions short and crisp; validate inputs with Zod/Pydantic and return actionable error strings (`isError: true`) telling the agent how to recover.
3. **Truncate & Paginate Outputs:** Cap response payloads (e.g. `limit`, `cursor`, byte cap) so large queries never flood the agent context window.
4. **Transport:** Support `stdio` for local CLIs and Streamable HTTP (`/mcp`) for remote servers (never legacy SSE-only).
