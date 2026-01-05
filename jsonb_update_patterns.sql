-- JSONB in-place update patterns
-- Fix: jsonb_set path argument must be text[] not text — fixed type in conditional set

-- 1. Merge (add/overwrite keys): use || operator
UPDATE events
SET metadata = metadata || '{"processed": true, "processed_at": "2025-12-01"}'::jsonb
WHERE id = 1;

-- 2. Remove a key: use #- operator
UPDATE events
SET metadata = metadata #- '{retry_count}'
WHERE metadata ? 'retry_count';

-- 3. Conditional set only if key missing
-- Fix: jsonb_set expects path as text[] ('{key}'), not text ('key')
UPDATE events
SET metadata = jsonb_set(
  metadata,
  '{status}'::text[],         -- correct: text array
  '"pending"'::jsonb,
  true                        -- create_if_missing = true
)
WHERE NOT (metadata ? 'status');

-- 4. Increment a numeric field
UPDATE events
SET metadata = jsonb_set(
  metadata,
  '{retry_count}'::text[],
  ((coalesce(metadata->>'retry_count', '0')::int + 1)::text)::jsonb
)
WHERE metadata ? 'retry_count';

-- 5. Append to JSONB array
UPDATE events
SET metadata = jsonb_set(
  metadata,
  '{tags}'::text[],
  (metadata->'tags') || '["archived"]'::jsonb
)
WHERE metadata ? 'tags';
