-- Check: cache_hit_ratio
-- Description: 缓存命中率
-- Threshold: WARNING < 95%, CRITICAL < 90%
-- Compatible: GP 7+
SELECT
    datname,
    ROUND(
        CASE WHEN blks_hit + blks_read = 0 THEN 100
        ELSE blks_hit * 100.0 / (blks_hit + blks_read)
        END, 2
    ) AS hit_ratio_pct,
    blks_hit,
    blks_read,
    CASE
        WHEN blks_hit + blks_read = 0 THEN 'OK'
        WHEN blks_hit * 100.0 / (blks_hit + blks_read) < 90 THEN 'CRITICAL'
        WHEN blks_hit * 100.0 / (blks_hit + blks_read) < 95 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_database
WHERE datname NOT IN ('template0', 'template1')
ORDER BY hit_ratio_pct;
