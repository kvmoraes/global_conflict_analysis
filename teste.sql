SELECT
    pid,
    state,
    wait_event_type,
    wait_event,
    now() - query_start AS tempo_execucao,
    LEFT(query, 150) AS consulta
FROM pg_stat_activity
WHERE datname = 'global_conflict_dw'
  AND state <> 'idle';