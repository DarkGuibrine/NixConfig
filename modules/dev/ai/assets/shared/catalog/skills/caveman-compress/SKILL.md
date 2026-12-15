---
name: caveman-compress
description: "Comprime arquivos AGENTS.md, CLAUDE.md ou docs de memoria para formato ultra-enxuto preservando 100% dos fatos e comandos. Use quando o usuario pedir para comprimir arquivos de contexto. NÃO use para editar codigo-fonte ou textos autorais (human-writing)."
compatibility: "Antigravity 2.0, Linux/NixOS"
metadata:
  opencode/autoinvoke: false
---

# Caveman Compress (Lossless Context Shrinker)

## Safety Guardrails
1. **Secret Block:** Abort immediately if the target file matches `.env*`, `*secret*`, `*.pem`, `*.key`, or contains raw tokens/credentials.
2. **External Backup First:** Save an untouched copy to `~/.local/share/antigravity/Nox-Workspace/backups/` (outside agent auto-discovery paths) before overwriting.

## Compression Rules
- Strip conversational filler, greetings, duplicated examples, and verbose prose transitions (~35–45% token reduction).
- Keep **100% verbatim**: file paths, CLI commands, URLs, numbers, limits, code blocks, and negations (`not`, `never`, `only`).
- Convert paragraphs into tight bulleted rules or tables. Verify zero factual loss before saving.
