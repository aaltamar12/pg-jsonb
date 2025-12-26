-- Safe JSONB schema migration: rename key without full rewrite
UPDATE transactions
SET metadata = (metadata - 'legacy_source') || jsonb_build_object('source', metadata->>'legacy_source')
WHERE metadata ? 'legacy_source';

-- Normalize nested arrays to rows for reporting
SELECT t.id, elem->>'tag' AS tag, elem->>'weight' AS weight
FROM transactions t, jsonb_array_elements(t.metadata->'tags') AS elem
WHERE jsonb_typeof(t.metadata->'tags') = 'array';
