# PostgreSQL

## Schema and roles

- In production, set a nonzero `lock_timeout` before `ALTER TABLE` and always use `CREATE INDEX CONCURRENTLY`.
- Never run `VACUUM FULL` on a live table.
- Set a nonzero `idle_in_transaction_session_timeout` for every app role.
- Set a nonzero `statement_timeout` for every reporting and AI role.

## Connections and queries

- Put PgBouncer in front of PostgreSQL before increasing `max_connections`.
- Enable `pg_stat_statements` at setup.
- Inspect plans and buffer usage with `EXPLAIN (ANALYZE, BUFFERS)` only when safe to execute the statement.
- If one query slows down, check whether its prepared statement switched to a generic plan. Leave the app running.
- Name columns explicitly in production code. Never use `SELECT *`.

## AI access

- Give agents a dedicated read-only role. Never share the app connection string.
- Remove write privileges, including inherited ones. `default_transaction_read_only = on` alone cannot prevent writes.
- Expose personal data only through masked views. Deny agents access to the underlying tables.

## Maintenance and recovery

- Test backups by restoring them in an isolated environment.
- Keep autovacuum on. Tune it per high-traffic table.
