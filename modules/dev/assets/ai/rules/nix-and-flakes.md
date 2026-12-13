---
trigger: glob
globs: "*.nix, flake.lock, .tack/*.toml"
description: "NixOS, Home Manager, Lix, and flake reproducibility and secret-safety guardrails."
---

# NixOS, Home Manager & Flake Guardrails

- **Verify Options First:** Query MCP `nixos` before inventing or assuming `nixpkgs`, NixOS, or Home Manager option names/types.
- **Secret Safety:** Never place plaintext secrets in `environment`, `home.file` inline text, or Nix string interpolation (all end up world-readable in `/nix/store`). Use `sops-nix` (`sops.templates` + `environmentFile` or secret paths).
- **Flake Hygiene:** Respect repository-local `AGENTS.md` (e.g., `/etc/nixos` dendritic rules and `tack` pins). Run `git add -N` or `git add` on new `.nix` files before evaluating flakes.
- **Validate Before Claiming Done:** Run `nix fmt` / `statix` / `deadnix` / `nix flake check` (or repo `just check`) before concluding Nix edits.
