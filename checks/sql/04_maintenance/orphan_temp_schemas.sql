-- Check: orphan_temp_schemas
-- Description: 孤立临时 schema 检测
-- Threshold: WARNING = 存在孤立 schema
-- Compatible: GP 7+
SELECT
    n.nspname AS orphan_schema,
    pg_size_pretty(pg_total_relation_size(n.oid)) AS schema_size,
    'WARNING' AS check_status
FROM pg_namespace n
WHERE n.nspname LIKE 'pg_temp_%'
  AND n.nspname NOT IN (
      SELECT 'pg_temp_' || sess_id::text
      FROM pg_stat_activity
      WHERE sess_id IS NOT NULL
  )
ORDER BY n.nspname;
