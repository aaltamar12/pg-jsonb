-- Sample JSONB documents for query and update pattern testing

CREATE TABLE IF NOT EXISTS events (
  id         SERIAL PRIMARY KEY,
  workspace_id INT   NOT NULL,
  metadata   JSONB  NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_events_metadata_gin ON events USING GIN (metadata);

INSERT INTO events (workspace_id, metadata, created_at) VALUES
  (1, '{"source":"api","user_id":42,"workspace_id":1,"tags":["billing","payment"],"amount":9900}',        now() - interval '5 days'),
  (1, '{"source":"webhook","user_id":43,"workspace_id":1,"tags":["auth"],"retry_count":2}',              now() - interval '4 days'),
  (2, '{"source":"api","user_id":50,"workspace_id":2,"tags":["billing"],"amount":25000}',                 now() - interval '3 days'),
  (2, '{"source":"import","user_id":51,"workspace_id":2,"tags":["import","csv"],"error":"bad_format"}',   now() - interval '2 days'),
  (1, '{"source":"api","user_id":42,"workspace_id":1,"tags":["billing","refund"],"amount":-5000}',        now() - interval '1 day');

CREATE TABLE IF NOT EXISTS users_jsonb (
  id       SERIAL PRIMARY KEY,
  metadata JSONB NOT NULL
);

INSERT INTO users_jsonb (metadata) VALUES
  ('{"name":"Alice","address":{"city":"Miami","state":"FL"},"plan":"pro"}'),
  ('{"name":"Bob","address":{"city":"New York","state":"NY"},"plan":"basic"}'),
  ('{"name":"Carol","address":{"city":"Austin","state":"TX"},"plan":"pro","beta":true}');
