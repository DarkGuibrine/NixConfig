---
name: gemini-api-dev
description: "Integra a Gemini API usando os SDKs atuais @google/genai e google-genai Python, structured outputs, tool calling e Live API. Use quando construir features com modelos Gemini. NÃO use para configurar o proprio Antigravity."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Gemini API & SDK Development

## Mandatory SDKs (Never Use Legacy Packages)
- **JS/TS:** `@google/genai` (never `@google/generative-ai`).
- **Python:** `google-genai` (never `google-generativeai`).
- Always verify latest model IDs and options via MCP `context7` before coding.

## Patterns
1. **Structured Outputs:** Pass `responseSchema` + `responseMimeType: "application/json"` instead of regex-parsing markdown JSON.
2. **Function Calling:** Keep tool schemas narrow and validate tool arguments before executing side effects.
3. **Context & Caching:** Use explicit context caching for large static prompts (>32k tokens) and stream responses (`generateContentStream`) for interactive UIs.
