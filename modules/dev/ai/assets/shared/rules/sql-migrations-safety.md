---
trigger: glob
globs: "*.sql, **/migrations/**, **/schema.prisma, **/drizzle/**"
description: "Zero-downtime SQL migration safety, FK indexing, lock-timeout, and data-integrity checks."
---

# SQL & Migration Safety Guardrails

- **Avoid Table Locks:** Set short `lock_timeout` and `statement_timeout`. Use `CREATE INDEX CONCURRENTLY` (outside transactions) for large live tables.
- **Expand-Contract:** Never rename/drop live columns or add `NOT NULL` without a safe default/backfill step. Add nullable or safely defaulted → backfill → enforce constraint → drop old later.
- **Indexes & Integrity:** Index foreign keys, frequent `WHERE`/`JOIN` columns, and columns used in RLS policies. Wrap multi-step state mutations in short transactions.
- **No Unconfirmed Destruction:** Never emit `DROP TABLE`, `DROP COLUMN`, or `TRUNCATE` on existing data without explicit user confirmation and backup note.
