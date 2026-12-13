---
name: database-and-sql
description: "Projeta schemas relacionais, queries SQL otimizadas, indices, transacoes, politicas RLS e migrations sem downtime. Use quando criar/alterar tabelas, SQL, Postgres, SQLite, Prisma ou Drizzle. NÃO use para contratos HTTP/REST externos (api-and-interface-design) ou codigo sem banco."
compatibility: "Antigravity 2.0, Linux/NixOS"
---

# Database & SQL Engineering

Design resilient relational schemas, fast indexed queries, and zero-downtime migrations.

## Schema & Data Types
- Use exact types: `bigint` / `UUIDv7` for keys, `timestamptz` for timestamps, `text` over arbitrary `varchar(n)`, `numeric` for money/precision (never `float`).
- Enforce invariants in the database (`NOT NULL`, `FOREIGN KEY`, `CHECK`, `UNIQUE`), not only in app code.

## Indexing & Query Performance
- Index every foreign key, frequent `WHERE`/`JOIN`/`ORDER BY` predicate, and columns referenced inside Postgres RLS policies.
- Use **cursor/keyset pagination** (`WHERE id > $cursor LIMIT n`) instead of deep `OFFSET` on large tables.
- Inspect slow queries with `EXPLAIN (ANALYZE, BUFFERS)`; watch for sequential scans on large tables, N+1 loops, and unindexed JSONB/text filters.
- Wrap RLS auth helpers in `(SELECT auth.uid())` so Postgres evaluates once per statement instead of per row.

## Transactions & Zero-Downtime Migrations
- Keep transactions short; **never** make external HTTP/network calls inside an open DB transaction.
- Follow **Expand → Migrate → Contract** for live schemas: set short `lock_timeout`, use `CREATE INDEX CONCURRENTLY`, add nullable/defaulted columns before backfilling and enforcing constraints.
