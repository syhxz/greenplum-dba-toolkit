-- Check: analyze_needed
-- Description: 缺失统计信息的表
-- Threshold: WARNING = 缺失统计
-- Compatible: GP 7+
SELECT
    smischema AS schema_name,
    smitable AS table_name,
    smisize AS table_size,
    smicols AS columns_missing_stats,
    'WARNING' AS check_status
FROM gp_toolkit.gp_stats_missing
ORDER BY smisize DESC
LIMIT 20;
