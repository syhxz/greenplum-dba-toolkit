-- Check: critical_settings
-- Description: 关键参数检查
-- Threshold: CRITICAL = 关键参数异常
-- Compatible: GP 7+
SELECT
    name,
    setting,
    unit,
    CASE
        WHEN name = 'gp_vmem_protect_limit' AND setting::int < 8192 THEN 'WARNING'
        WHEN name = 'statement_mem' AND setting::int < 125000 THEN 'WARNING'
        WHEN name = 'max_connections' AND setting::int > 500 THEN 'WARNING'
        WHEN name = 'gp_interconnect_type' AND setting != 'UDPIFC' THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_settings
WHERE name IN (
    'gp_vmem_protect_limit',
    'statement_mem',
    'max_statement_mem',
    'max_connections',
    'gp_interconnect_type',
    'optimizer',
    'gp_resource_manager',
    'wal_level',
    'fsync'
)
ORDER BY name;
