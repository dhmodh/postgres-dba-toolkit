SELECT
  pid,
  usename,
  state,
  now() - query_start AS runtime,
  query
FROM pg_stat_activity
WHERE state <> 'idle'
ORDER BY runtime DESC;

