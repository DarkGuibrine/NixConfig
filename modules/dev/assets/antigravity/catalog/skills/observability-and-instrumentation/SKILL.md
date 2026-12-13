---
name: observability-and-instrumentation
description: "Instrumenta logs JSON estruturados com traceId, metricas RED/USE e spans OpenTelemetry sem vazar PII. Use quando adicionar telemetria, logs ou alertas em servicos. NÃO use para debugar um erro especifico ja existente."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Observability & Instrumentation

## Rules
1. **Structured Logging:** Emit single-line JSON logs with `timestamp`, `level`, `service`, `requestId`/`traceId`, and `durationMs`. Never concatenate ad-hoc strings.
2. **Zero PII/Secrets in Logs:** Redact tokens, passwords, emails, and full request bodies by default.
3. **RED Metrics & Spans:** Instrument Rate, Errors, and Duration on HTTP/RPC/queue boundaries; propagate OpenTelemetry context across async jobs and outbound calls.
4. **Actionable Alerts:** Alert on symptoms (SLO burn rate, error spikes, queue lag), not noisy transient CPU ticks.
