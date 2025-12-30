# pg-jsonb

PostgreSQL JSONB patterns — GIN indexes, containment queries, update operators, schema migration.

## Patterns demonstrated

- GIN indexes: `jsonb_ops` (containment/key) vs `jsonb_path_ops` (path queries)
- Containment operator `@>` and key-exists operators `?`, `?|`, `?&`
- `jsonb_path_query` / `jsonb_path_exists` for JSONPath expressions
- In-place update: `||` merge, `#-` key removal, `jsonb_set` conditional
- Array normalization: expand JSONB arrays to rows with `jsonb_array_elements`
- Schema migration: key rename, type coercion, backfill patterns

## How to run

```bash
# Prerequisites: PostgreSQL 15+
psql -U postgres -f db/schema.sql
psql -U postgres -f sample_data.sql
psql -U postgres -f jsonb_update_patterns.sql
psql -U postgres -f schema_migration.sql
psql -U postgres -f jsonb_queries.sql
```

## Files

| File | Purpose |
|------|---------|
| `db/schema.sql` | Tables + GIN indexes |
| `jsonb_update_patterns.sql` | Merge, remove key, conditional set, array ops |
| `schema_migration.sql` | Key rename + type coercion migration |
| `jsonb_queries.sql` | Containment, path query, array expansion |
| `sample_data.sql` | Seed JSONB documents |
