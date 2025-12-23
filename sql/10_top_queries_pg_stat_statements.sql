-- Top resource-consuming queries from pg_stat_statements
-- Requires pg_stat_statements extension to be enabled at the server level.

\echo 'Checking if pg_stat_statements is available...'

SELECT EXISTS (
  SELECT 1
  FROM pg_extension
  WHERE extname = 'pg_stat_statements'
) AS pg_stat_statements_enabled;
\gset

\echo ''

\if :pg_stat_statements_enabled
  \echo 'pg_stat_statements is enabled. Showing top queries by total time.'

  SELECT
    queryid,
    calls,
    ROUND(total_exec_time::numeric, 2)               AS total_exec_time_ms,
    ROUND(mean_exec_time::numeric, 2)                AS mean_exec_time_ms,
    rows,
    shared_blks_hit,
    shared_blks_read,
    shared_blks_dirtied,
    shared_blks_written,
    query
  FROM pg_stat_statements
  ORDER BY total_exec_time DESC
  LIMIT 20;
\else
  \echo 'pg_stat_statements is NOT enabled on this server.'
  \echo 'To enable (superuser required):'
  \echo '  1. In postgresql.conf:'
  \echo '       shared_preload_libraries = ''pg_stat_statements'''
  \echo '  2. Restart PostgreSQL.'
  \echo '  3. In each database where you want stats:'
  \echo '       CREATE EXTENSION IF NOT EXISTS pg_stat_statements;'
\endif


