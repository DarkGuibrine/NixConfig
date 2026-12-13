---
name: performance-optimization
description: "Diagnostica gargalos medidos e otimiza latencia, CPU, memoria, queries lentas, Core Web Vitals e bundle size. Use quando o sistema estiver lento, pesado ou exigir benchmark antes/depois. NÃO use para bugs funcionais/crashes (systematic-debugging) ou limpeza estetica (code-simplifier)."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Performance Optimization

Measure first, attack the dominant bottleneck, and prove the improvement with before/after numbers under identical workload.

## Workflow
1. **Baseline Measurement (Mandatory):**
   - Capture reproducible metrics before editing: execution time (`hyperfine`/timer), CPU/memory profile, `EXPLAIN (ANALYZE, BUFFERS)`, bundle analyzer size, or Lighthouse/Core Web Vitals (`LCP`, `INP`, `CLS`).
2. **Hunt Dominant Bottlenecks:**
   - **Algorithmic:** Hidden `O(n^2)` loops, repeated linear scans inside loops, unnecessary sorting/copying.
   - **I/O & Concurrency:** Sequential awaits that can run via `Promise.all`/parallelism, N+1 DB/API queries, missing streaming/pagination, unbounded caches.
   - **Frontend/Runtime:** Render-blocking assets, oversized client bundles, layout thrashing, un-virtualized large lists, missing memoization on hot subtrees.
3. **Minimal Targeted Fix:**
   - Apply the smallest change addressing the #1 measured hotspot. Avoid premature micro-optimizations that hurt readability without measurable gain.
4. **Verify Gain & Correctness:**
   - Re-run the exact baseline benchmark + functional test suite. Report concrete before → after numbers and any memory/complexity trade-offs.
