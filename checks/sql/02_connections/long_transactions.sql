-- Check: long_transactions
-- Description: 运行超过 5 分钟的事务
-- Threshold: WARNING > 5 min, CRITICAL > 30 min
-- Compatible: GP 7+
SELECT
    pid,
    usename,
    datname,
    state,
    now() - xact_start AS duration,
    LEFT(query, 80) AS query_snippet,
    CASE
        WHEN now() - xact_start > interval '30 minutes' THEN 'CRITICAL'
        WHEN now() - xact_start > interval '5 minutes' THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_activity
WHERE state != 'idle'
  AND xact_start IS NOT NULL
  AND now() - xact_start > interval '5 minutes'
  AND backend_type = 'client backend'
ORDER BY duration DESC
LIMIT 20;
