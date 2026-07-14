-- Check: table_bloat
-- Description: 表膨胀检测
-- Threshold: WARNING > 30%, CRITICAL > 50%
-- Compatible: GP 7+
SELECT
    bdirelsize::text AS table_name,
    bdinspname AS schema_name,
    bdirelpages AS pages,
    bdiexppages AS expected_pages,
    CASE
        WHEN bdirelpages > 0 THEN
            ROUND((bdirelpages - bdiexppages)::numeric / bdirelpages * 100, 1)
        ELSE 0
    END AS bloat_pct,
    CASE
        WHEN bdirelpages > 0 AND (bdirelpages - bdiexppages)::numeric / bdirelpages > 0.5 THEN 'CRITICAL'
        WHEN bdirelpages > 0 AND (bdirelpages - bdiexppages)::numeric / bdirelpages > 0.3 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM gp_toolkit.gp_bloat_diag
ORDER BY bloat_pct DESC
LIMIT 20;
