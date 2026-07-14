-- Check: mirror_status
-- Description: Mirror 同步状态
-- Threshold: WARNING = not synced, CRITICAL = down
-- Compatible: GP 7+
SELECT
    content AS segment_id,
    hostname,
    port,
    role,
    preferred_role,
    status,
    mode,
    CASE
        WHEN status = 'd' THEN 'CRITICAL'
        WHEN mode != 's' THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM gp_segment_configuration
WHERE role = 'm'
ORDER BY content;
