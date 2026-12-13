# OWASP & Sharp Edges Checklist

## High-Value Audit Targets
- **Auth & Sessions:** Verify JWT `alg` pinning (reject `none`/HS256-RS256 confusion), signature verification, `exp`/`aud`/`iss` checks, `HttpOnly` + `Secure` + `SameSite` cookies, and server-side RBAC/ownership checks on every endpoint (IDOR).
- **Injection:** Parameterized SQL only (never string interpolation/f-strings); avoid `shell=True`, `eval`, `exec`, `dangerouslySetInnerHTML`; sanitize filenames and resolve canonical paths (`realpath` prefix check) against Path Traversal.
- **SSRF:** Block private/link-local/metadata IP ranges (`127.0.0.0/8`, `10.0.0.0/8`, `169.254.169.254`, `::1`, `fc00::/7`) after DNS resolution and disable open redirects on server-side fetchers.
- **Crypto Sharp Edges:** Never roll custom crypto; use CSPRNG (`secrets`/`crypto.randomBytes`), AEAD (`AES-GCM`/`ChaCha20-Poly1305`) with unique nonces, Argon2id/scrypt/bcrypt for passwords, and constant-time comparison (`hmac.compare_digest` / `timingSafeEqual`) for MACs/tokens.
- **CI/CD & Supply Chain:** Flag `${{ github.event.* }}` inside `run:`, unpinned `curl | sh`, overly broad `GITHUB_TOKEN` permissions, and unverified lockfile skips.
