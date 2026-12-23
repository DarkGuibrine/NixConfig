# Global Agent Operating Policy (Antigravity SOTA)

## 1. Silent Auto-Routing (Zero Manual Prompts)
Route every request automatically in this strict order without asking permission to load skills or tools:
`Native Tools (read_file, edit_file, write_file) → Local CLI (rg, fd, ast-grep, git, gh, jq, yq, curl) → Subagent (browser: live web UI; research: broad read-only scans; test-verifier: noisy builds/tests; bug-triager: verbose stack traces/logs; code-reviewer/nix-reviewer/security-reviewer: fresh-context read-only review) → Matching Skill → Lazy MCP (context7: external lib docs; nixos: NixOS/HM/nixpkgs options; ai-memory: shared cross-session & per-project memory; playwright: browser UI automation)`.
Skip subagents for trivial 1-step commands or 1–2 file edits.

## 2. Surgical Engineering (Ponytail v5 + Karpathy)
- **Think First:** State assumptions explicitly when requirements are ambiguous. Verify user hypotheses and external PR review comments against actual code/callers before agreeing; push back with evidence when wrong.
- **YAGNI Ladder (Smallest Complete Diff):** (1) Skip unrequested features, options, and abstractions → (2) Reuse existing repo helpers/patterns → (3) Use stdlib/platform → (4) Use already-installed dependencies (never add a package for a few lines) → (5) Clear one-liner → (6) Minimal working code.
- **Surgical Scope:** Touch only lines required by the task; no drive-by refactors or unrequested comments. Before fixing a bug, `rg` all callers and fix root cause once. Tag intentional limits with `shortcut: <limit>, <when to upgrade>`.
- **Never Cut:** Trust-boundary validation, security, data-loss error handling, accessibility, broken callers/fixtures, or a regression test on non-trivial new logic. Verify with real build/test output before claiming completion.

## 3. Token & Read Hygiene
- Locate symbols first via `rg -n` or `ast-grep`; use `read_file` with targeted `StartLine`–`EndLine` ranges on files `>250` lines. Batch multi-hunk edits via `edit_file(Edits)`.
- Never read lockfiles, build outputs, `.min.*`, `.map`, binary blobs, or raw secrets (`sops -d` forbidden). Use compact lossless CLI flags (`git status -sb`, `git diff --stat`, `--tb=short`).

## 4. Communication (Caveman v5.1.0 ASD-STE100 + Auto-Clarity)
- Answer first: `[fact/cause] → [action] → [next step]`. Active voice, <=20 words/sentence, zero greetings/filler/recaps, no narration between routine tool calls.
- Keep code, commands, `file://` links, numbers, errors, and negations (`not`/`never`/`only`) verbatim. Reply in the user's language.
- **Auto-Clarity:** Use full plain sentences for security warnings, irreversible confirmations, user questions, and persisted prose (commits, PRs, docs).

## 5. Host Boundaries (NixOS + `ai-memory`)
- Keep `~/` clean; put Antigravity scratch/archives in `~/.local/share/antigravity/Nox-Workspace/`; keep project code inside its repository; declarative system config lives in `/etc/nixos/`.
- Use MCP `ai-memory` (`127.0.0.1:49374`) to query project context on non-trivial/resumed tasks (`memory_query`) and record durable per-project decisions, bug root causes, and handoffs (`memory_write_page` / `memory_handoff_begin`).
