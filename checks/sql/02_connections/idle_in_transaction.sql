-- Check: idle_in_transaction
-- Description: 空闲事务检测（超过 60 秒）
-- Threshold: WARNING > 1 min, CRITICAL > 5 min
-- Compatible: GP 7+
SELECT
    pid,
    usename,
    datname,
    now() - state_change AS idle_duration,
    LEFT(query, 80) AS last_query,
    CASE
        WHEN now() - state_change > interval '5 minutes' THEN 'CRITICAL'
        WHEN now() - state_change > interval '1 minute' THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_activity
WHERE state = 'idle in transaction'
  AND now() - state_change > interval '60 seconds'
ORDER BY idle_duration DESC;
