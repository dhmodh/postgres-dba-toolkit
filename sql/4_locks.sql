SELECT
  blocked_act.pid                    AS blocked_pid,
  blocking_act.pid                   AS blocking_pid,
  blocked_act.query                  AS blocked_query,
  blocking_act.query                 AS blocking_query,
  now() - blocked_act.query_start    AS blocked_duration
FROM pg_locks blocked
JOIN pg_locks blocking
  ON blocking.locktype = blocked.locktype
 AND blocking.database IS NOT DISTINCT FROM blocked.database
 AND blocking.relation IS NOT DISTINCT FROM blocked.relation
 AND blocking.pid <> blocked.pid
JOIN pg_stat_activity blocked_act  ON blocked.pid   = blocked_act.pid
JOIN pg_stat_activity blocking_act ON blocking.pid  = blocking_act.pid
WHERE NOT blocked.granted
  AND blocking.granted
ORDER BY blocked_duration DESC;

