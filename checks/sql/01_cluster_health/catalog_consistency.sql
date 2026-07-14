-- Check: catalog_consistency
-- Description: 系统目录一致性（无效数据库检查）
-- Threshold: CRITICAL = 存在异常
-- Compatible: GP 7+
SELECT
    dbid,
    isprimary,
    content,
    valid,
    definedprimary,
    CASE
        WHEN NOT valid THEN 'CRITICAL'
        ELSE 'OK'
    END AS check_status
FROM gp_toolkit.gp_pgdatabase_invalid;
