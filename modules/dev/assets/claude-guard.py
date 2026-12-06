import json
import re
import sys

DENY_COMMANDS = [
    (r"(?:^|[;&|]\s*)rm\s+-[^\n]*r[^\n]*\s+(/|~|\$HOME|/home/gui/?)(?:\s|$|[;&|])",
     "Remoção recursiva em raiz ou $HOME."),
    (r"rm\s+-[^\n]*r[^\n]*\s+[^\n]*(\.config/opencode|\.local/share/opencode|\.local/share/ai-memory|Obsidian Vault)",
     "Remoção de dados do OpenCode, ai-memory ou do vault."),
    (r"\bgit\s+push\b[^\n]*\s(--force|-f)(\s|$|[;&|])",
     "git push --force sem --force-with-lease."),
    (r"\bgit\s+reset\s+--hard\b", "git reset --hard descarta alterações."),
    (r"\bgit\s+clean\s+-[^\n]*f", "git clean -f apaga arquivos não rastreados."),
    (r"\b(mkfs\.[a-z0-9]+|dd\s+if=[^\n]*of=/dev/)", "Operação destrutiva de disco."),
    (r"\bsops\s+(-d|--decrypt|decrypt)\b", "Nunca decifrar segredos do sops."),
    (r"(^|[;&|\s])(cat|head|tail|less|more|bat|grep|rg|sed|awk|cp|mv|scp|curl)\b[^\n]*"
     r"(\.env(\.(?!example|sample|template)\S+)?\b|id_rsa|id_ed25519|\.pem\b|\.ssh/)",
     "Leitura de arquivo sensível pelo shell."),
]

ASK_COMMANDS = [
    (r"\bchmod\s+-R\b", "chmod recursivo."),
    (r"(?:^|[;&|\s])(printenv|export\s+-p)\b|(?:^|[;&|]\s*)env\s*($|[;&|])", "Dump do ambiente pode expor segredos."),
]

SECRET_PATH = re.compile(
    r"(^|/)\.env(\.(?!example$|sample$|template$)[^/]+)?$"
    r"|/\.ssh/|/\.gnupg/|/\.aws/"
    r"|/(id_rsa|id_ed25519|credentials\.json|auth\.json|\.netrc)$|/gh/hosts\.yml$"
    r"|\.(pem|key|p12|pfx)$",
    re.IGNORECASE,
)


def decide(decision, reason):
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": decision,
            "permissionDecisionReason": f"claude-guard: {reason}",
        }
    }, ensure_ascii=False))
    sys.exit(0)


def main():
    try:
        payload = json.load(sys.stdin)
    except ValueError:
        decide("ask", "entrada do hook inválida.")

    tool = payload.get("tool_name", "")
    args = payload.get("tool_input", {}) or {}

    if tool == "Bash":
        cmd = args.get("command", "")
        for pattern, reason in DENY_COMMANDS:
            if re.search(pattern, cmd):
                decide("deny", reason)
        for pattern, reason in ASK_COMMANDS:
            if re.search(pattern, cmd):
                decide("ask", reason)
    elif tool in ("Read", "Write", "Edit", "MultiEdit", "NotebookEdit"):
        path = args.get("file_path") or args.get("notebook_path") or ""
        if SECRET_PATH.search(path):
            decide("deny", f"arquivo sensível ({path}).")


if __name__ == "__main__":
    main()
