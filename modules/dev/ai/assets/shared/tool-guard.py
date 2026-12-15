import argparse
import json
import re
import sys

DENY_COMMANDS = [
    (
        r"(?:^|[;&|]\s*)rm\s+-[^\n]*r[^\n]*\s+(/|~|\$HOME|/home/gui/?)(?:\*|\s|$|[;&|])",
        "Remoção recursiva em raiz ou $HOME.",
    ),
    (
        r"rm\s+-[^\n]*r[^\n]*\s+[^\n]*(\.config/opencode|\.local/share/opencode|\.local/share/ai-memory|Obsidian Vault|\.gemini)",
        "Remoção de dados do OpenCode, ai-memory, Antigravity ou do vault Obsidian.",
    ),
    (
        r"\bgit\s+push\b[^\n]*\s(--force|-f)(\s|$|[;&|])",
        "git push --force sem --force-with-lease.",
    ),
    (r"\bgit\s+reset\s+--hard\b", "git reset --hard descarta alterações."),
    (r"\bgit\s+clean\s+-[^\n]*f", "git clean -f apaga arquivos não rastreados."),
    (r"\b(mkfs\.[a-z0-9]+|dd\s+if=[^\n]*of=/dev/)", "Operação destrutiva de disco."),
    (r"\bsops\s+(-d|--decrypt|decrypt)\b", "Nunca decifrar segredos do sops."),
    (r"(^|[;&|()\s\"'])\s*(env\s+(?:-i\s+)?(?:\w+=\S+\s+)*)?(sudo|doas|pkexec)\b", "Escalonamento de privilégio bloqueado."),
    (
        r"(^|[;&|\s])(cat|head|tail|less|more|bat|grep|rg|sed|awk|cp|mv|scp|curl)\b[^\n]*"
        r"(\.env(\.(?!example|sample|template)\S+)?\b|id_rsa|id_ed25519|\.pem\b|\.ssh/|jetski-standalone-oauth-token|gh/hosts\.yml|auth\.json)",
        "Leitura de arquivo sensível pelo shell.",
    ),
]

ASK_COMMANDS = [
    (r"\bchmod\s+-R\b", "chmod recursivo."),
    (
        r"(?:^|[;&|\s])(printenv|export\s+-p)\b|(?:^|[;&|]\s*)env\s*($|[;&|])",
        "Dump do ambiente pode expor segredos.",
    ),
]

SECRET_PATH = re.compile(
    r"(^|/)\.env(\.(?!example$|sample$|template$)[^/]+)?$"
    r"|/\.ssh/|/\.gnupg/|/\.aws/"
    r"|/(id_rsa|id_ed25519|credentials\.json|auth\.json|\.netrc|jetski-standalone-oauth-token)$|/gh/hosts\.yml$"
    r"|\.git-credentials$|\.docker/config\.json$|\.kube/config$|/gh/hosts\.yml$"
    r"|/\.config/sops/age/|/\.config/gh/"
    r"|/secrets/[^/]+\.yaml$"
    r"|\.(pem|key|p12|pfx)$",
    re.IGNORECASE,
)


def decide_claude(decision, reason):
    print(
        json.dumps(
            {
                "hookSpecificOutput": {
                    "hookEventName": "PreToolUse",
                    "permissionDecision": decision,
                    "permissionDecisionReason": f"ai-tool-guard: {reason}",
                }
            },
            ensure_ascii=False,
        )
    )
    sys.exit(0)


def decide_antigravity(decision, reason=None):
    out = {"decision": decision}
    if reason:
        out["reason"] = f"Blocked by safety guard: {reason}"
    print(json.dumps(out, ensure_ascii=False))
    sys.exit(0)


def check_command(cmd):
    for pattern, reason in DENY_COMMANDS:
        if re.search(pattern, cmd):
            return "deny", reason
    for pattern, reason in ASK_COMMANDS:
        if re.search(pattern, cmd):
            return "ask", reason
    return None, None


def run_claude():
    try:
        payload = json.load(sys.stdin)
    except ValueError:
        decide_claude("ask", "entrada do hook inválida.")

    tool = payload.get("tool_name", "")
    args = payload.get("tool_input", {}) or {}

    if tool == "Bash":
        decision, reason = check_command(args.get("command", ""))
        if decision:
            decide_claude(decision, reason)
    elif tool in ("Read", "Write", "Edit", "MultiEdit", "NotebookEdit"):
        path = args.get("file_path") or args.get("notebook_path") or ""
        if SECRET_PATH.search(path):
            decide_claude("deny", f"arquivo sensível ({path}).")


def run_antigravity():
    raw = sys.stdin.read()
    if not raw.strip():
        decide_antigravity("allow")

    try:
        payload = json.loads(raw)
    except ValueError:
        decide_antigravity("deny", "invalid hook payload.")

    tool_call = payload.get("toolCall", {}) or {}
    tool = tool_call.get("name", "")
    args = tool_call.get("args", {}) or {}

    if tool == "run_command":
        decision, reason = check_command(args.get("CommandLine", ""))
        if decision in ("deny", "ask"):
            decide_antigravity("deny", reason)
    elif tool in ("read_file", "write_file", "edit_file"):
        path = args.get("Path", "")
        if SECRET_PATH.search(path):
            decide_antigravity("deny", f"sensitive path ({path}).")

    decide_antigravity("allow")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", choices=("claude", "antigravity"), default="claude")
    opts = parser.parse_args()

    if opts.mode == "antigravity":
        run_antigravity()
    else:
        run_claude()


if __name__ == "__main__":
    main()
