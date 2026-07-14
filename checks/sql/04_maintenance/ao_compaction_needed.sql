-- Check: ao_compaction_needed
-- Description: AO 表隐藏行比例（需要 compaction）
-- Threshold: WARNING > 20%, CRITICAL > 50%
-- Compatible: GP 7+
SELECT
    n.nspname AS schema_name,
    c.relname AS table_name,
    CASE WHEN c.relstorage = 'a' THEN 'AO' WHEN c.relstorage = 'c' THEN 'AOCO' END AS storage_type,
    pg_size_pretty(pg_relation_size(c.oid)) AS table_size,
    (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count AS total_rows,
    (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).hidden_count AS hidden_rows,
    CASE
        WHEN (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count > 0 THEN
            ROUND((gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).hidden_count * 100.0 /
                  (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count, 1)
        ELSE 0
    END AS hidden_pct,
    CASE
        WHEN (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count > 0 AND
             (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).hidden_count * 100.0 /
             (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count > 50 THEN 'CRITICAL'
        WHEN (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count > 0 AND
             (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).hidden_count * 100.0 /
             (gp_toolkit.__gp_aovisimap_hidden_info(c.oid)).total_count > 20 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relstorage IN ('a', 'c')
  AND n.nspname NOT IN ('pg_catalog', 'information_schema', 'gp_toolkit')
  AND c.relkind = 'r'
ORDER BY hidden_pct DESC
LIMIT 20;
