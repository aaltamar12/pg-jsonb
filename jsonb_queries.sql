-- JSONB query patterns: containment, path queries, array expansion

-- 1. Containment: find all records where metadata contains specific key-value
SELECT id, metadata
FROM events
WHERE metadata @> '{"source": "api"}'::jsonb;

-- 2. Key exists
SELECT id FROM events WHERE metadata ? 'retry_count';

-- 3. Any of these keys exist
SELECT id FROM events WHERE metadata ?| ARRAY['error', 'failure', 'timeout'];

-- 4. All of these keys must exist
SELECT id FROM events WHERE metadata ?& ARRAY['user_id', 'workspace_id'];

-- 5. JSONPath query (PostgreSQL 12+)
SELECT id,
  jsonb_path_query(metadata, '$.tags[*]') AS tag
FROM events
WHERE jsonb_path_exists(metadata, '$.tags[*] ? (@ == "billing")');

-- 6. Expand JSONB array to rows
SELECT e.id, tag.value AS tag
FROM events e,
  jsonb_array_elements_text(e.metadata->'tags') AS tag(value)
WHERE e.metadata ? 'tags';

-- 7. Aggregate JSONB arrays back from rows
SELECT
  workspace_id,
  jsonb_agg(DISTINCT metadata->>'category') AS categories
FROM events
GROUP BY workspace_id;

-- 8. Nested path query
SELECT id,
  metadata #>> '{address, city}' AS city
FROM users_jsonb
WHERE metadata #> '{address}' ? 'city';
