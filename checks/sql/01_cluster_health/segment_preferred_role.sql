-- Check: segment_preferred_role
-- Description: Segment 是否在 preferred role 上运行
-- Threshold: WARNING > 0 not preferred, CRITICAL > 2 not preferred
-- Compatible: GP 7+
SELECT
    content AS segment_id,
    hostname,
    port,
    role AS current_role,
    preferred_role,
    CASE
        WHEN role != preferred_role THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM gp_segment_configuration
WHERE role != preferred_role
ORDER BY content;
