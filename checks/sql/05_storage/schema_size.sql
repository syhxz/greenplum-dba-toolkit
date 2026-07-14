-- Check: schema_size
-- Description: 按 Schema 统计大小
-- Threshold: INFO only
-- Compatible: GP 7+
SELECT
    n.nspname AS schema_name,
    pg_size_pretty(SUM(pg_total_relation_size(c.oid))) AS total_size,
    COUNT(*) AS table_count
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema', 'gp_toolkit', 'pg_toast')
  AND c.relkind IN ('r', 'p')
GROUP BY n.nspname
ORDER BY SUM(pg_total_relation_size(c.oid)) DESC;
