---
trigger: glob
globs: ".github/workflows/*.yml, .github/workflows/*.yaml, .forgejo/workflows/*.yml, Dockerfile*, Containerfile*, docker-compose*.yml, docker-compose*.yaml, justfile, Justfile"
description: "CI/CD injection safety, pinned actions/images, and minimal multi-stage container guardrails."
---

# CI/CD & Container Guardrails

- **No Expression Injection:** Never interpolate untrusted `${{ github.event.* }}` (PR titles, bodies, branch names, comments) directly inside `run:` shell scripts. Pass them via `env:` and double-quote `"$VAR"`.
- **Least Privilege:** Declare explicit minimal `permissions:` at workflow/job level (`contents: read` by default). Avoid `pull_request_target` with checkout of untrusted fork head.
- **Pin Supply Chain:** Pin third-party actions to full commit SHAs or verified tags; pin container base images to explicit version tags or digests (never `:latest` in production).
- **Minimal Containers:** Use multi-stage builds, non-root `USER`, `.dockerignore`, and never bake secrets or tokens into `ARG`, `ENV`, or image layers.
