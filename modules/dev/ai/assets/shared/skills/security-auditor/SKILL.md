---
name: security-auditor
description: "Executa auditoria ofensiva e defensiva de seguranca (OWASP, authn/authz, injecao, segredos, criptografia e supply-chain/CI). Use quando buscar vulnerabilidades, modelar ameacas ou revisar codigo sensivel de seguranca. NÃO use para code review comum de estilo/legibilidade."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Security Auditor (Trail of Bits Methodology)

Perform adversarial, high-confidence security auditing focused on real exploit paths rather than generic lint noise.

## Audit Workflow
- For non-trivial auth, crypto, secret, or CI diffs, delegate an isolated read-only pass to `security-reviewer`.
1. **Map Trust Boundaries & Entry Points:** Identify every attacker-controlled input (HTTP params, headers, webhooks, files, CLI args, CI event payloads, DB rows from untrusted tenants).
2. **Verify High-Impact Vulnerability Classes:**
   - **Authn / Authz:** Missing middleware, broken object-level auth (IDOR), tenant isolation/RLS gaps, JWT/session validation flaws, privilege escalation.
   - **Injection & Execution:** SQLi, Command Injection (`shell=True`/unquoted bash), SSRF, Path Traversal, XSS/DOM sinks, insecure deserialization, template injection.
   - **Secrets & Config:** Hardcoded tokens/keys, secrets baked into `/nix/store` or Docker layers, permissive CORS, missing CSRF/rate limits on sensitive flows.
   - **Sharp Edges & Supply Chain:** Weak/misused crypto primitives, non-constant-time secret comparisons, unsafe CI `pull_request_target` / `${{ github.event.* }}`, dependency typosquatting/unpinned scripts.
3. **Consult Deep Checklist:** Read `./references/owasp-and-sharp-edges.md` when reviewing auth, crypto, web headers, or CI pipelines.
4. **Confidence Gate:** Verify each suspect path in source code before reporting. Do not report theoretical issues without a plausible reachability/exploit path.
5. **Output:** Ranked by Severity (`Critical` → `Low`) with `path:line`, exploit scenario, blast radius, and minimal concrete remediation.
