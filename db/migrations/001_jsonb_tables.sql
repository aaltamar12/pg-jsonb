-- Flexible metadata with JSONB
CREATE TABLE products (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID NOT NULL,
  name       TEXT NOT NULL,
  sku        TEXT NOT NULL,
  price_cents BIGINT NOT NULL,
  attributes JSONB NOT NULL DEFAULT '{}',
  variants   JSONB NOT NULL DEFAULT '[]',
  metadata   JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- GIN index for full JSONB containment queries
CREATE INDEX products_attributes_gin_idx ON products USING GIN (attributes);
-- Path-specific index for frequent lookups
CREATE INDEX products_color_idx ON products ((attributes->>'color'));
CREATE INDEX products_tags_idx  ON products USING GIN ((attributes->'tags'));

-- Check constraint: variants must be an array
ALTER TABLE products ADD CONSTRAINT variants_is_array CHECK (jsonb_typeof(variants) = 'array');
