#!/usr/bin/env python3
"""Valida o cofre `ai/brain/` (links, índice e ausência de segredos).

Regras verificadas:
  1. todo wikilink `[[nota]]` aponta para `ai/brain/<nota>.md` existente;
  2. toda nota `.md` do cofre linka de volta para `[[00-INDEX]]`;
  3. `ai/brain/00-INDEX.md` lista todas as notas do cofre;
  4. nenhum padrão de segredo/chave privada aparece nas notas.

Uso: check-brain-links.py [ai/brain]
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

INDEX = "00-INDEX"
WIKILINK = re.compile(r"\[\[([^\]|#]+)(?:[#|][^\]]*)?\]\]")
FENCE = re.compile(r"^```.*?^```", re.S | re.M)
SECRET_PATTERNS = [
    re.compile(r"AGE-SECRET-KEY-1[A-Z0-9]{50,}"),
    re.compile(r"BEGIN (?:OPENSSH|RSA|DSA|EC|PGP|AGE) PRIVATE KEY"),
    re.compile(r"ENC\[AES256_GCM,"),
]


def strip_fenced_code(text: str) -> str:
    return FENCE.sub("", text)


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else "ai/brain")
    if not root.is_dir():
        print(f"::error::cofre '{root}' não encontrado")
        return 1

    notes = sorted(root.glob("*.md"))
    if not notes:
        print(f"::error::nenhuma nota .md em '{root}'")
        return 1

    names = {note.stem for note in notes}
    errors: list[str] = []

    index = root / f"{INDEX}.md"
    if not index.is_file():
        errors.append(f"{index}: nota de índice ausente")

    for note in notes:
        text = strip_fenced_code(note.read_text(encoding="utf-8"))

        for match in SECRET_PATTERNS:
            if match.search(text):
                errors.append(
                    f"{note}: padrão de segredo/chave privada detectado (remova o valor)"
                )

        if note.stem != INDEX and f"[[{INDEX}]]" not in text:
            errors.append(f"{note}: não linka de volta para [[{INDEX}]]")

        for target in WIKILINK.findall(text):
            target = target.strip()
            if target not in names:
                errors.append(f"{note}: wikilink quebrado [[{target}]]")

    if index.is_file():
        index_text = strip_fenced_code(index.read_text(encoding="utf-8"))
        linked = {target.strip() for target in WIKILINK.findall(index_text)}
        for name in sorted(names - linked - {INDEX}):
            errors.append(f"{index}: nota '{name}' não está listada no índice")

    if errors:
        for error in errors:
            print(f"::error file={error.split(':', 1)[0]}::{error}")
        print(f"\n{len(errors)} problema(s) encontrado(s) no cofre '{root}'.")
        return 1

    print(f"ai/brain OK: {len(notes)} notas, links e índice consistentes.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
