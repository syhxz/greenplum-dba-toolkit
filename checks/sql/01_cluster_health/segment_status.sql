-- Check: segment_status
-- Description: Segment 存活状态检查
-- Threshold: WARNING = 1 down, CRITICAL > 1 down
-- Compatible: GP 7+
SELECT
    hostname,
    port,
    dbid,
    content,
    role,
    preferred_role,
    status,
    mode,
    CASE
        WHEN status = 'd' THEN 'CRITICAL'
        ELSE 'OK'
    END AS check_status
FROM gp_segment_configuration
WHERE role = 'p'
ORDER BY content;
