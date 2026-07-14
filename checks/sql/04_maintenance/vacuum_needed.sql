-- Check: vacuum_needed
-- Description: 需要 VACUUM 的表
-- Threshold: WARNING dead_tup > 10%, CRITICAL > 30%
-- Compatible: GP 7+
SELECT
    schemaname,
    relname,
    n_live_tup,
    n_dead_tup,
    ROUND(n_dead_tup * 100.0 / NULLIF(n_live_tup + n_dead_tup, 0), 1) AS dead_pct,
    last_autovacuum,
    CASE
        WHEN n_dead_tup * 100.0 / NULLIF(n_live_tup + n_dead_tup, 0) > 30 THEN 'CRITICAL'
        WHEN n_dead_tup * 100.0 / NULLIF(n_live_tup + n_dead_tup, 0) > 10 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_user_tables
WHERE n_dead_tup > 10000
ORDER BY n_dead_tup DESC
LIMIT 20;
