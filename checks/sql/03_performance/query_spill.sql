-- Check: query_spill
-- Description: 当前 Spill to disk 的查询
-- Threshold: WARNING = 存在, CRITICAL = 多个
-- Compatible: GP 7+
SELECT
    sess_id,
    usename,
    datname,
    LEFT(query, 80) AS query_snippet,
    now() - query_start AS duration,
    'WARNING' AS check_status
FROM pg_stat_activity
WHERE state = 'active'
  AND query ILIKE '%spill%'
  AND backend_type = 'client backend'
ORDER BY duration DESC;
