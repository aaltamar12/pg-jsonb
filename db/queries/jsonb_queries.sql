-- Various JSONB query patterns

-- 1. Containment operator @>
SELECT id, name, attributes
FROM products
WHERE attributes @> '{"color": "red", "size": "L"}';

-- 2. Key existence
SELECT id, name FROM products WHERE attributes ? 'warranty';
SELECT id, name FROM products WHERE attributes ?| ARRAY['discount', 'clearance'];
SELECT id, name FROM products WHERE attributes ?& ARRAY['color', 'size'];

-- 3. Path extraction
SELECT id, name,
  attributes->>'color' AS color,
  (attributes->'dimensions'->>'width')::NUMERIC AS width_cm,
  attributes#>>'{shipping,weight_kg}' AS weight
FROM products;

-- 4. jsonb_array_elements — expand variants
SELECT
  p.id,
  p.name,
  v->>'sku' AS variant_sku,
  (v->>'price_cents')::BIGINT AS variant_price
FROM products p, jsonb_array_elements(p.variants) v
WHERE workspace_id = :workspace_id;

-- 5. Aggregate into JSONB
SELECT workspace_id, jsonb_agg(jsonb_build_object('id', id, 'name', name)) AS products
FROM products
WHERE attributes @> '{"featured": true}'
GROUP BY workspace_id;

-- 6. Update specific key without rewriting whole document
UPDATE products
SET attributes = jsonb_set(attributes, '{stock}', to_jsonb(100))
WHERE id = :product_id;

-- 7. Remove key
UPDATE products
SET attributes = attributes - 'temp_discount'
WHERE attributes ? 'temp_discount';
