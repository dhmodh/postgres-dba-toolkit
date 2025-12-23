-- Simple index bloat estimate using pg_stat_all_indexes and pg_class
-- Note: this is an approximation, not a replacement for pgstattuple.

SELECT
  schemaname,
  relname        AS table_name,
  indexrelname   AS index_name,
  pg_relation_size(indexrelid)                       AS index_bytes,
  pg_size_pretty(pg_relation_size(indexrelid))       AS index_size,
  idx_scan,
  idx_tup_read,
  idx_tup_fetch
FROM pg_stat_all_indexes
JOIN pg_class c ON c.oid = indexrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY pg_relation_size(indexrelid) DESC
LIMIT 50;


