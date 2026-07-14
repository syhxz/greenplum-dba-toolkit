-- Check: connection_summary
-- Description: 连接数统计与使用率
-- Threshold: WARNING > 70%, CRITICAL > 85%
-- Compatible: GP 7+
SELECT
    state,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / current_setting('max_connections')::int, 1) AS pct_of_max,
    CASE
        WHEN COUNT(*) * 100.0 / current_setting('max_connections')::int > 85 THEN 'CRITICAL'
        WHEN COUNT(*) * 100.0 / current_setting('max_connections')::int > 70 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_activity
WHERE backend_type = 'client backend'
GROUP BY state
ORDER BY count DESC;
