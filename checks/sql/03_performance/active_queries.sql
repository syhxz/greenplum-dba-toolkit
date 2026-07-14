-- Check: active_queries
-- Description: 当前活跃查询（含 Resource Group）
-- Threshold: INFO only
-- Compatible: GP 7+
SELECT
    pid,
    usename,
    datname,
    rsgname,
    state,
    now() - query_start AS duration,
    LEFT(query, 100) AS query_snippet
FROM pg_stat_activity a
LEFT JOIN pg_resgroup_get_status_for_pid(a.pid) r ON true
WHERE state = 'active'
  AND backend_type = 'client backend'
  AND pid != pg_backend_pid()
ORDER BY duration DESC
LIMIT 20;
