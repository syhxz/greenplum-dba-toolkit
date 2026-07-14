-- Check: table_size_top
-- Description: Top 20 大表
-- Threshold: INFO only
-- Compatible: GP 7+
SELECT
    schemaname || '.' || tablename AS table_name,
    pg_size_pretty(pg_total_relation_size(schemaname || '.' || tablename)) AS total_size,
    pg_total_relation_size(schemaname || '.' || tablename) AS size_bytes
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema', 'gp_toolkit')
ORDER BY size_bytes DESC
LIMIT 20;
