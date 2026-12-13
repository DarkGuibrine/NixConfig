---
name: subagent-orchestration
description: "Orquestra execucao paralela em subagentes isolados ou branches para tarefas amplas com 3+ frentes independentes. Use quando implementar planos grandes, varreduras multi-modulo ou frentes sem estado compartilhado. NÃO use para tarefas sequenciais acopladas ou mudancas pequenas."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Subagent Orchestration

Scale throughput and protect the primary context window by delegating independent work slices to focused subagents.

## When to Split
Only fan out when 3+ subtasks have **disjoint file ownership** or read-only exploration scope. Keep sequential, tightly coupled edits in the main session.

## Dispatch Protocol
1. **Choose the Right Subagent & Workspace:**
   - Broad read-only search/audit → `research` (`Workspace: "inherit"`).
   - Parallel code edits in disjoint modules → `self` (`Workspace: "share"` or `"branch"`).
   - Noisy builds/linters/test suites → `test-verifier` (`model: flash`, read-only).
   - Stack traces, logs, and caller tracing → `bug-triager` (`model: flash`, read-only).
   - Adversarial diff/security review → `code-reviewer` or `security-reviewer` (`Workspace: "inherit"`, read-only).
2. **Write Self-Contained Briefs:** Subagents do not see prior chat context unless told. Every brief must include:
   - Exact files owned (and forbidden files).
   - Concrete goal, YAGNI constraints, and surgical read rules (`rg -n` + ranged `read_file`).
   - Exact verification command the subagent must run before reporting back.
   - Required output format (concise summary, changed paths, command output).
3. **Never Poll:** After `invoke_subagent`, continue parallel independent work or end turn to receive wakeup notifications.
4. **Two-Stage Gate Before Integration:** Verify (a) spec compliance against requirements and (b) diff cleanliness + passing tests after merging isolated workspaces.
