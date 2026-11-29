#!/usr/bin/env python3
"""Extrator determinístico da estrutura Nix para o Graphify.

O Graphify 0.9.x não traz gramática tree-sitter para Nix (`CODE_EXTENSIONS`
não inclui `.nix`), então este script faz a extração estrutural por regex
ancorada e grava um `graphify-out/graph.json` no formato node-link do
NetworkX — o mesmo que `graphify cluster-only`, `query`, `path` e `explain`
consomem.

Regras de segurança:
  * nunca abre arquivos sob `secrets/` — apenas registra o nome do arquivo
    referenciado por `defaultSopsFile`;
  * nunca imprime conteúdo de arquivos, apenas contagens e ids.

Uso:
    graphify-nix [RAIZ]        # RAIZ padrão: diretório atual
"""

from __future__ import annotations

import json
import os
import re
import sys
from collections import Counter
from pathlib import Path

# --------------------------------------------------------------------------
# Escopo do rastreamento
# --------------------------------------------------------------------------

SCAN_DIRS = ("modules", "hosts", "pkgs", "overlays", ".forgejo", "ai")
ROOT_FILES = ("flake.nix", "README.md", "AGENTS.md", "AGENT.md")
SKIP_DIRS = {"graphify-out", ".git", "secrets", "result", ".direnv", "__pycache__"}
TEXT_SUFFIXES = {".nix", ".md", ".sh", ".py", ".yml", ".yaml"}

# --------------------------------------------------------------------------
# Padrões (todos determinísticos e ancorados em tokens Nix reais)
# --------------------------------------------------------------------------

RE_PATH_TOKEN = re.compile(r"(?<![\w./-])(\.{1,2}/[A-Za-z0-9_./-]+)")
RE_IMPORT_CALL = re.compile(r"\bimport\s+(\.{1,2}/[A-Za-z0-9_./-]+)")
RE_OPTION_DEF = re.compile(
    r"^ {0,4}options\.([A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*)",
    re.M,
)
RE_OPTION_BLOCK = re.compile(r"^  options\s*=\s*\{", re.M)
RE_DESKTOP_REF = re.compile(r"\bconfig\.desktop\b")
RE_SPECIAL_ARG = re.compile(r"\b(hostMonitor|hostUser)\b")
RE_NETBIRD_HOST = re.compile(r"\bnetbirdIps\.([A-Za-z][A-Za-z0-9_]*)")
RE_INVENTORY_REF = re.compile(
    r"(?:\bconfig\.)?\binventory\.([A-Za-z_][A-Za-z0-9_]*)"
)
RE_HOST_DEF = re.compile(
    r"\bhosts\.([A-Za-z][A-Za-z0-9_]*)(?:\.(?:nixos|home))?\s*="
)
RE_ROLE_IMPL = re.compile(r"\broles\.([a-z][A-Za-z0-9_-]*)\.(?:nixos|home)\b")
RE_ROLES_LIST = re.compile(r"\broles\s*=\s*\[([^\]]*)\]", re.S)
RE_QUOTED = re.compile(r'"([^"]+)"')
RE_INPUT_REF = re.compile(r"\binputs\.([A-Za-z_][A-Za-z0-9_-]*)")
RE_SERVICE_ENABLE = re.compile(
    r"\bservices\.([A-Za-z0-9_][A-Za-z0-9_.-]*?)\.enable\s*=\s*"
    r"(?:true|lib\.mk(?:Default|Force)\s+true)"
)
RE_CONTAINER = re.compile(r"\bcontainers\.([A-Za-z0-9_-]+)\s*=\s*\{")
RE_SYSTEMD_UNIT = re.compile(
    r"\bsystemd\.services\.(?:\"([^\"]+)\"|([A-Za-z0-9_@.-]+))"
)
RE_SOPS_SECRET = re.compile(
    r"sops\.(?:secrets|placeholder)\.\"([^\"]+)\""
)
RE_CALL_PACKAGE = re.compile(r"callPackage\s+(\./[A-Za-z0-9_./-]+\.nix)")
RE_PLATFORM = re.compile(r"\bsystem\s*=\s*\"(x86_64-linux|aarch64-linux)\"")
RE_WIKILINK = re.compile(r"\[\[([^\]|#]+)(?:[#|][^\]]*)?\]\]")
RE_BACKTICK_PATH = re.compile(r"`([A-Za-z0-9_./-]+\.(?:nix|md|sh|py|yml|yaml))`")
RE_MD_TITLE = re.compile(r"^#\s+(.+)$", re.M)
RE_HOSTNAME = re.compile(r"\bnetwork(?:ing)?\.hostName\s*=\s*\"([^\"]+)\"")

# --------------------------------------------------------------------------
# Estado do grafo
# --------------------------------------------------------------------------

nodes: dict[str, dict] = {}
edges: list[dict] = []
declared_roles: set[str] = set()
declared_hosts: set[str] = set()


def rel(path: Path, root: Path) -> str:
    return path.resolve().relative_to(root).as_posix()


def add_node(
    node_id: str,
    label: str,
    file_type: str,
    source_file: str,
    **attrs: object,
) -> None:
    """Cria o nó uma única vez; atributos posteriores apenas completam lacunas."""
    existing = nodes.get(node_id)
    if existing is None:
        node = {
            "id": node_id,
            "label": label,
            "file_type": file_type,
            "source_file": source_file,
        }
        node.update({k: v for k, v in attrs.items() if v is not None})
        nodes[node_id] = node
        return
    for key, value in attrs.items():
        if value is not None and key not in existing:
            existing[key] = value


def add_edge(source: str, target: str, relation: str, source_file: str) -> None:
    if source == target:
        return
    edges.append(
        {
            "source": source,
            "target": target,
            "relation": relation,
            "confidence": "EXTRACTED",
            "source_file": source_file,
            "weight": 1.0,
        }
    )


# --------------------------------------------------------------------------
# Utilidades de leitura/limpeza
# --------------------------------------------------------------------------


def strip_nix_comments(text: str) -> str:
    """Remove comentários `#` fora de strings, preservando `''` e `"`."""
    out_lines: list[str] = []
    for line in text.splitlines():
        in_string = False
        escaped = False
        cut = len(line)
        for index, char in enumerate(line):
            if escaped:
                escaped = False
                continue
            if char == "\\" and in_string:
                escaped = True
                continue
            if char == '"':
                in_string = not in_string
                continue
            if char == "#" and not in_string:
                cut = index
                break
        out_lines.append(line[:cut])
    return "\n".join(out_lines)


def read_text(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return ""


def option_block_children(text: str, opening_brace: int) -> list[str]:
    """Filhos diretos de um bloco `options = { ... }` (sem descer em submodules)."""
    depth = 0
    end = opening_brace
    for index in range(opening_brace, len(text)):
        char = text[index]
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                end = index
                break
    block = text[opening_brace + 1 : end]

    children: list[str] = []
    depth = 0
    for line in block.splitlines():
        if depth == 0:
            match = re.match(r"\s*([A-Za-z_][A-Za-z0-9_'-]*)\s*=", line)
            if match:
                children.append(match.group(1))
        depth += line.count("{") - line.count("}")
    return children


def resolve_nix_path(token: str, base_dir: Path, root: Path) -> Path | None:
    """Resolve `./x`, `../x`, `../../x/default.nix` para um arquivo existente."""
    candidate = (base_dir / token).resolve()
    for probe in (candidate, candidate.with_suffix(".nix"), candidate / "default.nix"):
        try:
            probe.relative_to(root)
        except ValueError:
            continue
        if probe.is_file() and probe.suffix == ".nix":
            return probe
    return None


def is_ignored_by_import_tree(path: Path, root: Path) -> bool:
    relpath = rel(path, root)
    if not relpath.startswith(("modules/", "hosts/")):
        return False
    return any(part.startswith("_") for part in Path(relpath).parts)


# --------------------------------------------------------------------------
# Extração por arquivo
# --------------------------------------------------------------------------


def index_nix(path: Path, root: Path, known_inputs: set[str]) -> None:
    relpath = rel(path, root)
    file_id = f"nix:{relpath}"
    text = strip_nix_comments(read_text(path))

    auto_imported = (
        relpath.startswith(("modules/", "hosts/"))
        and not is_ignored_by_import_tree(path, root)
    )
    add_node(
        file_id,
        relpath,
        "code",
        relpath,
        language="nix",
        auto_imported=auto_imported,
    )
    if not auto_imported and relpath.startswith(("modules/", "hosts/")):
        nodes[file_id]["explicit_import"] = True

    base_dir = path.parent

    # --- imports de arquivos/diretórios Nix -------------------------------
    import_tokens = set(RE_PATH_TOKEN.findall(text)) | set(
        RE_IMPORT_CALL.findall(text)
    )
    for token in sorted(import_tokens):
        target = resolve_nix_path(token, base_dir, root)
        if target is None:
            # Só arquivos de segredo viram nó: nunca abrimos o conteúdo,
            # apenas registramos o nome do arquivo referenciado.
            if token.endswith((".yaml", ".yml")) and "secrets/" in token:
                secret_name = Path(token).name
                secret_id = f"secretfile:{secret_name}"
                add_node(
                    secret_id,
                    f"secretfile:{secret_name}",
                    "concept",
                    relpath,
                    kind="secret_file",
                )
                add_edge(file_id, secret_id, "loads_secret_file", relpath)
            continue
        add_edge(file_id, f"nix:{rel(target, root)}", "imports", relpath)

    # --- hosts e roles ----------------------------------------------------
    for host in set(RE_HOST_DEF.findall(text)):
        declared_hosts.add(host)
        add_node(f"host:{host}", f"host:{host}", "concept", relpath, kind="host")
        add_edge(file_id, f"host:{host}", "configures_host", relpath)
        platform = RE_PLATFORM.search(text)
        hostname = RE_HOSTNAME.search(text)
        if platform:
            nodes[f"host:{host}"].setdefault("platform", platform.group(1))
        if hostname:
            nodes[f"host:{host}"].setdefault("hostname", hostname.group(1))

    for role in set(RE_ROLE_IMPL.findall(text)):
        declared_roles.add(role)
        add_node(f"role:{role}", f"role:{role}", "concept", relpath, kind="role")
        add_edge(file_id, f"role:{role}", "implements_role", relpath)

    # `hosts.<h>.roles = [ "desktop" "dev" ]` — liga host -> role
    for host in set(RE_HOST_DEF.findall(text)):
        block = RE_ROLES_LIST.search(text)
        if block is None:
            continue
        for role in RE_QUOTED.findall(block.group(1)):
            add_edge(
                f"host:{host}",
                f"role:{role}",
                "activates_role",
                relpath,
            )

    # --- opções customizadas ---------------------------------------------
    for option in sorted(set(RE_OPTION_DEF.findall(text))):
        add_node(
            f"option:{option}",
            f"option:{option}",
            "concept",
            relpath,
            kind="option",
        )
        add_edge(file_id, f"option:{option}", "defines_option", relpath)

    # Blocos `options = { ... }` (module DSL): registra os filhos diretos.
    for block in RE_OPTION_BLOCK.finditer(text):
        collected = option_block_children(text, block.end() - 1)
        for child in collected:
            add_node(
                f"option:{child}",
                f"option:{child}",
                "concept",
                relpath,
                kind="option",
            )
            add_edge(file_id, f"option:{child}", "defines_option", relpath)

    if RE_DESKTOP_REF.search(text):
        add_node(
            "option:desktop",
            "option:desktop",
            "concept",
            "modules/nixos/roles/desktop/interfaces/default.nix",
            kind="option",
        )
        add_edge(file_id, "option:desktop", "reads_option", relpath)

    for special in sorted(set(RE_SPECIAL_ARG.findall(text))):
        add_node(
            f"specialarg:{special}",
            f"specialarg:{special}",
            "concept",
            "modules/flake/hosts.nix",
            kind="special_arg",
        )
        add_edge(file_id, f"specialarg:{special}", "uses_special_arg", relpath)

    for key in sorted(set(RE_INVENTORY_REF.findall(text))):
        add_node(
            f"option:inventory.{key}",
            f"option:inventory.{key}",
            "concept",
            "modules/flake/inventory.nix",
            kind="option",
        )
        add_edge(file_id, f"option:inventory.{key}", "reads_option", relpath)

    # Dependência cruzada entre hosts via IP da malha (ex.: omega -> Alfa:11434).
    for peer in sorted(set(RE_NETBIRD_HOST.findall(text))):
        host_name = {"alfa": "Alfa", "omega": "omega"}.get(peer, peer)
        add_node(
            f"host:{host_name}",
            f"host:{host_name}",
            "concept",
            relpath,
            kind="host",
        )
        add_edge(file_id, f"host:{host_name}", "depends_on_host", relpath)

    # --- inputs do flake --------------------------------------------------
    for input_name in sorted(set(RE_INPUT_REF.findall(text))):
        if known_inputs and input_name not in known_inputs:
            continue
        add_node(
            f"input:{input_name}",
            f"input:{input_name}",
            "concept",
            ".tack/pins.toml",
            kind="flake_input",
        )
        add_edge(file_id, f"input:{input_name}", "uses_input", relpath)

    # --- serviços, containers e unidades systemd --------------------------
    for service in sorted(set(RE_SERVICE_ENABLE.findall(text))):
        add_node(
            f"service:{service}",
            f"service:{service}",
            "concept",
            relpath,
            kind="nixos_service",
        )
        add_edge(file_id, f"service:{service}", "enables_service", relpath)

    for container in sorted(set(RE_CONTAINER.findall(text))):
        add_node(
            f"container:{container}",
            f"container:{container}",
            "concept",
            relpath,
            kind="container",
        )
        add_edge(file_id, f"container:{container}", "runs_container", relpath)

    for quoted, bare in set(RE_SYSTEMD_UNIT.findall(text)):
        unit = quoted or bare
        add_node(f"unit:{unit}", f"unit:{unit}", "concept", relpath, kind="systemd_unit")
        add_edge(file_id, f"unit:{unit}", "defines_unit", relpath)

    # --- segredos (somente nomes, nunca valores) ---------------------------
    for secret in sorted(set(RE_SOPS_SECRET.findall(text))):
        add_node(
            f"secret:{secret}",
            f"secret:{secret}",
            "concept",
            relpath,
            kind="sops_secret",
        )
        add_edge(file_id, f"secret:{secret}", "uses_secret", relpath)

    # --- pacotes customizados --------------------------------------------
    for package in sorted(set(RE_CALL_PACKAGE.findall(text))):
        target = (base_dir / package).resolve()
        try:
            target_rel = rel(target, root)
        except ValueError:
            continue
        add_edge(f"nix:{relpath}", f"nix:{target_rel}", "packages", relpath)


def index_document(path: Path, root: Path) -> None:
    relpath = rel(path, root)
    file_id = f"doc:{relpath}"
    text = read_text(path)
    suffix = path.suffix.lower()

    if suffix == ".md":
        title_match = RE_MD_TITLE.search(text)
        label = title_match.group(1).strip() if title_match else relpath
        file_type = "document"
    else:
        label = relpath
        file_type = "code"

    add_node(file_id, label, file_type, relpath, language=suffix.lstrip("."))

    # Links internos do cofre Obsidian (`[[nota]]`).
    for link in sorted(set(RE_WIKILINK.findall(text))):
        name = link.strip()
        target = root / "ai" / "brain" / f"{name}.md"
        if target.is_file():
            add_edge(file_id, f"doc:ai/brain/{name}.md", "links_to", relpath)

    # Caminhos citados em backticks viram evidência de impacto real.
    for mention in sorted(set(RE_BACKTICK_PATH.findall(text))):
        target = (root / mention).resolve()
        if not target.is_file():
            continue
        try:
            target_rel = rel(target, root)
        except ValueError:
            continue
        if target_rel.endswith(".nix"):
            add_edge(file_id, f"nix:{target_rel}", "mentions", relpath)
        else:
            add_edge(file_id, f"doc:{target_rel}", "mentions", relpath)

    # Workflows de CI tocam o flake: registra a aresta para análise de impacto.
    if relpath.startswith(".forgejo/workflows/") and re.search(
        r"nix (?:flake|build|run|develop|eval)", text
    ):
        add_edge(file_id, "nix:flake.nix", "validates", relpath)


# --------------------------------------------------------------------------
# Inputs do flake (lidos do flake.nix gerado, fonte canônica)
# --------------------------------------------------------------------------


def read_flake_inputs(root: Path) -> set[str]:
    """Inputs declarados em `.tack/pins.toml` (ou no bloco `inputs` do flake antigo)."""
    pins_path = root / ".tack" / "pins.toml"
    if pins_path.is_file():
        text = read_text(pins_path)
        return set(re.findall(r"^\[inputs\.([A-Za-z0-9_-]+)\]", text, re.M))

    flake_path = root / "flake.nix"
    text = read_text(flake_path)
    match = re.search(r"^\s{2}inputs\s*=\s*\{(.*?)^\s{2}\};", text, re.S | re.M)
    if not match:
        return set()
    body = match.group(1)
    return set(re.findall(r"^    ([A-Za-z0-9_-]+)(?:\.url)?\s*=", body, re.M))


# --------------------------------------------------------------------------
# Coleta de arquivos
# --------------------------------------------------------------------------


def iter_files(root: Path) -> list[Path]:
    candidates: list[Path] = []
    for name in ROOT_FILES:
        path = root / name
        if path.is_file():
            candidates.append(path)
    for directory in SCAN_DIRS:
        base = root / directory
        if not base.is_dir():
            continue
        for path in sorted(base.rglob("*")):
            if path.is_dir():
                continue
            if any(part in SKIP_DIRS for part in path.relative_to(root).parts):
                continue
            if path.suffix.lower() not in TEXT_SUFFIXES:
                continue
            if path.is_symlink() and not path.exists():
                continue
            candidates.append(path)
    return candidates


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path.cwd()).resolve()
    if not (root / "flake.nix").is_file():
        print(f"[graphify-nix] {root} não parece ser a raiz do flake.", file=sys.stderr)
        return 2

    known_inputs = read_flake_inputs(root)
    files = iter_files(root)

    for path in files:
        if path.suffix.lower() == ".nix":
            index_nix(path, root, known_inputs)
        else:
            index_document(path, root)

    # Nós de input declarados no flake (mesmo que nenhum módulo os use).
    for input_name in sorted(known_inputs):
        add_node(
            f"input:{input_name}",
            f"input:{input_name}",
            "concept",
            ".tack/pins.toml",
            kind="flake_input",
        )

    # Deduplica arestas idênticas mantendo a primeira evidência.
    seen: set[tuple[str, str, str]] = set()
    unique_edges: list[dict] = []
    for edge in edges:
        key = (edge["source"], edge["target"], edge["relation"])
        if key in seen:
            continue
        seen.add(key)
        unique_edges.append(edge)

    out_dir = root / "graphify-out"
    out_dir.mkdir(exist_ok=True)
    graph = {
        "directed": True,
        "multigraph": False,
        "graph": {
            "generator": "graphify-nix",
            "root": root.as_posix(),
            "nix_files": sum(1 for f in files if f.suffix.lower() == ".nix"),
        },
        "nodes": sorted(nodes.values(), key=lambda node: node["id"]),
        "links": sorted(
            unique_edges,
            key=lambda edge: (edge["source"], edge["target"], edge["relation"]),
        ),
    }
    graph_path = out_dir / "graph.json"
    graph_path.write_text(json.dumps(graph, indent=1, ensure_ascii=False), encoding="utf-8")

    extraction_path = out_dir / "nix-extraction.json"
    extraction_path.write_text(
        json.dumps(
            {"nodes": graph["nodes"], "edges": unique_edges, "hyperedges": []},
            indent=1,
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )

    relations = Counter(edge["relation"] for edge in unique_edges)
    degree: Counter[str] = Counter()
    for edge in unique_edges:
        degree[edge["source"]] += 1
        degree[edge["target"]] += 1

    print(f"[graphify-nix] raiz: {root}")
    print(f"[graphify-nix] arquivos indexados: {len(files)}")
    print(f"[graphify-nix] nós: {len(graph['nodes'])} | arestas: {len(unique_edges)}")
    print(
        "[graphify-nix] relações: "
        + ", ".join(f"{name}={count}" for name, count in relations.most_common())
    )
    print("[graphify-nix] top hubs:")
    for node_id, count in degree.most_common(8):
        print(f"  {count:>3}  {nodes[node_id]['label']}")
    print(f"[graphify-nix] escrito em {rel(graph_path, root)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
