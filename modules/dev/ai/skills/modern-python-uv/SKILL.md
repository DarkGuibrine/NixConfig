---
name: modern-python-uv
description: "Aplica toolchain moderna Python com uv, ruff, tipagem estrita ty/pyright, pytest e PEP 723. Use quando criar scripts ou projetos Python modernos. NÃO use para projetos legados travados em Poetry/pip sem pedido de migracao."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Modern Python (uv + ruff + strict typing)

## Rules
1. **Package & Script Execution:** Use `uv sync`, `uv add`, `uv run` (or PEP 723 `# /// script` headers for standalone tools). Never run global `pip install`.
2. **Code & Typing:** Target Python 3.12+ idioms (`pathlib.Path`, `dataclasses`/Pydantic, explicit return/arg type hints). Avoid bare `except:` and `shell=True` in `subprocess`.
3. **Quality Gate:** Run `uv run ruff check .`, `uv run ruff format --check .`, typechecker (`ty`/`pyright`), and `uv run pytest --tb=short` before concluding.
