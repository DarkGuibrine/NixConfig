---
name: webapp-testing-playwright
description: "Escreve testes E2E Playwright resilientes com locators acessiveis getByRole, isolamento de estado e zero sleeps fixos. Use quando criar ou estabilizar suites E2E web. NÃO use para testes unitarios puros de funcoes."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Playwright E2E Testing

## Rules
1. **Resilient Locators:** Prefer `getByRole`, `getByLabel`, `getByText` over brittle CSS/XPath selectors (`data-testid` as fallback).
2. **Zero Arbitrary Sleeps:** Never use `page.waitForTimeout(...)`. Rely on web-first auto-waiting assertions (`await expect(locator).toBeVisible()`).
3. **State Isolation:** Use fresh `BrowserContext`/storageState per test; clean up or seed isolated test fixtures so tests run safely in parallel.
4. **Diagnostics:** Configure trace/screenshot/video retention `on-first-retry` or `retain-on-failure` for fast root-cause debugging.
