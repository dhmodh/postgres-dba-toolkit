-- Connection and database activity overview

-- Per-database connection and cache statistics
SELECT
  datname,
  numbackends                                      AS connections,
  xact_commit,
  xact_rollback,
  blks_read,
  blks_hit,
  ROUND(
    CASE
      WHEN blks_read + blks_hit = 0 THEN 100.0
      ELSE 100.0 * blks_hit / (blks_read + blks_hit)
    END,
    2
  )                                                AS cache_hit_ratio_pct
FROM pg_stat_database
WHERE datname NOT IN ('template0', 'template1')
ORDER BY connections DESC, datname;

\echo ''
\echo 'Connection states (current sessions)'

-- Breakdown of sessions by state
SELECT
  datname,
  state,
  COUNT(*) AS sessions
FROM pg_stat_activity
GROUP BY datname, state
ORDER BY datname, state;


