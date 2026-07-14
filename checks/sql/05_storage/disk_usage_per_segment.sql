-- Check: disk_usage_per_segment
-- Description: 各 Segment 磁盘使用均衡性
-- Threshold: WARNING 偏差 > 15%, CRITICAL 偏差 > 30%
-- Compatible: GP 7+
SELECT
    dfhostname AS hostname,
    dfdevice AS device,
    dfspace AS free_bytes,
    pg_size_pretty(dfspace) AS free_space,
    CASE
        WHEN dfspace < (SELECT AVG(dfspace) * 0.7 FROM gp_toolkit.gp_disk_free) THEN 'CRITICAL'
        WHEN dfspace < (SELECT AVG(dfspace) * 0.85 FROM gp_toolkit.gp_disk_free) THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM gp_toolkit.gp_disk_free
ORDER BY dfspace;
