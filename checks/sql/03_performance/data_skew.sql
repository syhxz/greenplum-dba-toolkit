-- Check: data_skew
-- Description: 数据倾斜检测（Top 20 倾斜表）
-- Threshold: WARNING skccoeff > 0.1, CRITICAL > 0.3
-- Compatible: GP 7+
SELECT
    skcrelname AS table_name,
    skccoeff AS skew_coefficient,
    CASE
        WHEN skccoeff > 0.3 THEN 'CRITICAL'
        WHEN skccoeff > 0.1 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM gp_toolkit.gp_skew_coefficients
WHERE skccoeff > 0.05
ORDER BY skccoeff DESC
LIMIT 20;
