-- Long-running transactions and idle-in-transaction sessions

SELECT
  pid,
  datname,
  usename,
  state,
  backend_xid,
  backend_xmin,
  backend_start,
  xact_start,
  query_start,
  now() - xact_start    AS xact_duration,
  now() - query_start   AS query_duration,
  query
FROM pg_stat_activity
WHERE xact_start IS NOT NULL
ORDER BY xact_duration DESC
LIMIT 50;

\echo ''
\echo 'Idle in transaction sessions (potential bloat risk)'

SELECT
  pid,
  datname,
  usename,
  state,
  xact_start,
  now() - xact_start AS xact_duration,
  query
FROM pg_stat_activity
WHERE state = 'idle in transaction'
ORDER BY xact_duration DESC
LIMIT 50;


