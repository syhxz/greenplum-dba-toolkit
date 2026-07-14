-- Check: temp_files
-- Description: 临时文件使用统计
-- Threshold: WARNING > 1GB, CRITICAL > 10GB
-- Compatible: GP 7+
SELECT
    datname,
    temp_files,
    pg_size_pretty(temp_bytes) AS temp_size,
    CASE
        WHEN temp_bytes > 10737418240 THEN 'CRITICAL'
        WHEN temp_bytes > 1073741824 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_database
WHERE temp_bytes > 0
ORDER BY temp_bytes DESC;
