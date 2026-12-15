---
name: rust-safety-and-idioms
description: "Aplica idiomatismo Rust seguro com fronteiras unsafe minimas, erros tipados e async sem bloqueio. Use quando escrever ou auditar crates Rust. NÃO use para outras linguagens."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Rust Safety & Idioms

## Rules
1. **Error Handling:** Never use `.unwrap()` or `.expect()` in production/library paths (return `Result` with `thiserror` in libs, `anyhow` in binaries).
2. **`unsafe` Discipline:** Avoid `unsafe` unless strictly needed; isolate in the smallest module with an explicit `// SAFETY: ...` invariant comment explaining why UB is impossible.
3. **Async & Concurrency:** Never hold `std::sync::Mutex` across `.await` or run blocking I/O on async runtime threads (`spawn_blocking`).
4. **Verify:** Run `cargo clippy --all-targets -- -D warnings` and `cargo test`.
