-- JSONB update and merge patterns

-- Shallow merge (append/overwrite keys)
UPDATE transactions
SET metadata = metadata || '{"source": "api_v2", "verified": true}'::jsonb
WHERE id = $1;

-- Remove a nested key
UPDATE transactions
SET metadata = metadata #- '{payment,raw_response}'
WHERE id = $1;

-- Conditional set — only if key absent
UPDATE transactions
SET metadata = jsonb_set(metadata, '{processed_at}', to_jsonb(NOW()::text), true)
WHERE metadata -> 'processed_at' IS NULL;

-- Aggregate JSONB arrays across rows
SELECT jsonb_agg(elem)
FROM transactions t, jsonb_array_elements(t.metadata -> 'tags') AS elem
WHERE t.workspace_id = $1;
