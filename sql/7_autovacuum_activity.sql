-- Autovacuum and vacuum/analyze activity overview

\echo 'Tables with most dead tuples and last autovacuum/analyze times'

SELECT
  schemaname,
  relname,
  n_dead_tup,
  last_autovacuum,
  last_analyze,
  last_autoanalyze
FROM pg_stat_all_tables
WHERE n_dead_tup IS NOT NULL
ORDER BY n_dead_tup DESC
LIMIT 50;

\echo ''
\echo 'Current vacuum/autovacuum progress'

SELECT
  p.pid,
  a.datname,
  a.usename,
  p.phase,
  p.relid::regclass AS relation,
  p.heap_blks_total,
  p.heap_blks_scanned,
  p.heap_blks_vacuumed
FROM pg_stat_progress_vacuum p
JOIN pg_stat_activity a ON a.pid = p.pid
ORDER BY a.datname, a.usename;


