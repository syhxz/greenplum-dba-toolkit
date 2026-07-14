-- Check: resource_group_usage
-- Description: Resource Group CPU/内存使用率
-- Threshold: WARNING CPU > 80%, CRITICAL CPU > 95%
-- Compatible: GP 7+
SELECT
    rsgname,
    num_running AS running_queries,
    num_queueing AS queued_queries,
    cpu_usage AS cpu_usage_pct,
    memory_usage AS memory_usage_pct,
    CASE
        WHEN cpu_usage::numeric > 95 THEN 'CRITICAL'
        WHEN cpu_usage::numeric > 80 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM gp_toolkit.gp_resgroup_status
ORDER BY cpu_usage DESC;
