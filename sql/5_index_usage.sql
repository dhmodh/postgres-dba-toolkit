SELECT
  schemaname,
  relname AS table,
  indexrelname AS index,
  idx_scan
FROM pg_stat_user_indexes
ORDER BY idx_scan ASC
LIMIT 20;

