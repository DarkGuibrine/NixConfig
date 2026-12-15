---
name: document-workflows
description: "Processa, extrai e gera documentos PDF, DOCX, XLSX e CSV via scripts Python/uv e CLIs locais sem poluir o contexto. Use quando manipular arquivos binarios de escritorio ou planilhas. NÃO use para arquivos Markdown comuns."
compatibility: "Antigravity 2.0, Linux/NixOS"
metadata:
  opencode/autoinvoke: false
---

# Document Workflows (PDF / DOCX / XLSX)

## Rules
1. **Inspect Without Dumping:** Never load huge binary/CSV blobs into context. Run targeted Python scripts via `uv run --with <pkg>` (e.g., `pypdf`/`pdfplumber`, `python-docx`, `openpyxl`) to inspect metadata, page counts, sheet names, and sample rows first.
2. **Deterministic Output:** Generate or transform documents via reproducible scripts, then verify output integrity (non-empty, expected page/row count, valid XML/PDF structure).
3. **Clean Workspace:** Put temporary conversions in `/tmp` or `Nox-Workspace/temporarios/`, keeping only requested deliverables in the target path.
