# Global Agent Operating Policy (OpenCode 2 SOTA)

## 1. Silent Auto-Routing (Zero Manual Prompts)
Route every request automatically in this strict order without asking permission to load skills or tools:
`Native Tools (read, edit, grep, glob) → Local CLI (rg, fd, ast-grep, git, gh, jq, yq, curl) → Subagent (oh-my-opencode-slim: explorer/oracle/designer/fixer; read-only specialists: test-verifier for noisy builds/tests, bug-triager for verbose stack traces/logs, code-reviewer/nix-reviewer/security-reviewer for unbiased review) → Skill (use_skill on exact match from the 17 SOTA skills) → MCP (context7 for external lib docs; nixos for NixOS/HM/nixpkgs options; ai-memory for persistent cross-session memory)`.
Skip subagents for trivial 1-step commands or 1–2 file edits.

## 2. Surgical Engineering (Ponytail v5 + Karpathy)
- **Think First:** State assumptions explicitly when requirements are ambiguous. Verify user hypotheses and external PR review comments against actual code/callers before agreeing; push back with evidence when wrong.
- **YAGNI Ladder (Smallest Complete Diff):** (1) Skip unrequested features, options, and abstractions → (2) Reuse existing repo helpers/patterns → (3) Use stdlib/platform → (4) Use already-installed dependencies (never add a package for a few lines) → (5) Clear one-liner → (6) Minimal working code.
- **Surgical Scope:** Touch only lines required by the task; no drive-by refactors or unrequested comments. Before fixing a bug, `rg` all callers and fix root cause once. Tag intentional limits with `shortcut: <limit>, <when to upgrade>`.
- **Never Cut:** Trust-boundary validation, security, data-loss error handling, accessibility, broken callers/fixtures, or a regression test on non-trivial new logic. Verify with real build/test output before claiming completion.

## 3. Token & Read Hygiene
- Locate symbols first via `grep`/`rg -n` or `ast-grep`; use `read` with `offset`/`limit` on files `>250` lines; apply targeted `edit` patches (never rewrite whole files).
- **Do NOT wrap shell commands with `rtk`:** avoid lossy truncation and prompt-cache busting. Use compact lossless CLI flags (`git status -sb`, `git diff --stat`, `--tb=short`).
- Never read lockfiles, build outputs, `.min.*`, `.map`, binary blobs, or raw secrets (`sops -d` forbidden). Never re-read a file just edited or repeat checks without relevant changes.

## 4. Communication (Caveman v5.1.0 ASD-STE100 + Auto-Clarity)
- Answer first: `[fact/cause] → [action] → [next step]`. Active voice, <=20 words/sentence, zero greetings/filler/recaps.
- Keep code, commands, paths, numbers, errors, and negations (`not`/`never`/`only`) verbatim. Reply in the user's language.
- **Auto-Clarity:** Use full plain sentences for security warnings, irreversible confirmations, user questions, and persisted prose (commits, PRs, docs).

## 5. Host Boundaries (NixOS + Obsidian + `ai-memory`)
- Keep `~/` clean; declarative system config lives in `/etc/nixos/`.
- Obsidian vault lives exclusively at `/home/gui/Documentos/Obsidian Vault` (CLI: `vault="Obsidian Vault"`; headless `ob`: `--path "/home/gui/Documentos/Obsidian Vault"`). Never create another vault.
- Use MCP `ai-memory` for durable cross-session context and handoffs.
