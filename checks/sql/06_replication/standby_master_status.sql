-- Check: standby_master_status
-- Description: Standby Master 状态
-- Threshold: WARNING = not synced, CRITICAL = down
-- Compatible: GP 7+
SELECT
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
WHERE content = -1 AND role = 'm';
