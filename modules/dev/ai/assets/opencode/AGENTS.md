# Global Agent Operating Policy (OpenCode 2 SOTA)

## 1. Silent Auto-Routing (Zero Manual Prompts)
Route every request automatically in this strict order without asking permission to load skills or tools:
`Native Tools (read, edit, grep, glob) → Local CLI (rg, fd, ast-grep, git, gh, jq, yq, curl) → Subagent (oh-my-opencode-slim: explorer/oracle/designer/fixer/observer; read-only specialists: test-verifier for noisy builds/tests, bug-triager for verbose stack traces/logs, code-reviewer/nix-reviewer/security-reviewer for unbiased review) → Skill (call the skill tool with the exact ID, or mention @skill-id, on exact match) → MCP (context7 for external lib docs; nixos for NixOS/HM/nixpkgs options; ai-memory for persistent cross-session memory; playwright for browser UI automation)`.
Skip subagents for trivial 1-step commands or 1–2 file edits. Subagents run in the background with fresh context: give paths, scope, and acceptance criteria; reuse the returned `sessionID` for follow-ups on the same deliverable instead of launching a new child.

### Subagent Delegation Contract
- Match the specialist to the job: `explorer` recon, `oracle` architecture/high-risk trade-offs, `designer` UI/UX, `fixer` bounded edits, `observer` images/PDFs, `bug-triager` logs/stack traces, `test-verifier` noisy builds/tests, `code-reviewer` adversarial diff review, `nix-reviewer` `/etc/nixos` flake changes, `security-reviewer` auth/secrets/exposed APIs, `infra-ops-auditor` Quadlets/firewall/CI, `ui-qa-auditor` WCAG/UI QA.
- Every brief states objective, target paths or scope, acceptance check, and expected output shape (`path:line`, concise report). Read-only agents must return findings without edits.
- Keep review scopes small: `code-reviewer` and `nix-reviewer` (Flash) cover routine diffs; reserve `security-reviewer` (Pro) for small, focused security scopes (few files). Split wide diffs into focused scopes instead of fanning out three full-diff reviewers.
- Parallelize only independent read-only lanes (typically 2–4); never overlap write scopes. Use slash commands (`/review`, `/security`, `/debug`, `/verify`, `/nix-review`, `/infra-audit`, `/ui-qa`, `/plan`, `/commit`, `/pr`, `/pins-update`, `/skill`, `/caveman`) when they match the workflow.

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

## 5. Host Boundaries (NixOS + `ai-memory`)
- Keep `~/` clean; declarative system config lives in `/etc/nixos/`.
- Use MCP `ai-memory` (`127.0.0.1:49374`) to query project context on non-trivial/resumed tasks (`memory_query`) and read maintained pages when relevant. Write a durable page (`memory_write_page`) only when the user explicitly asks to remember something; use `memory_handoff_begin` only when the session is wrapping up.
