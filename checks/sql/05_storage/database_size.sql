-- Check: database_size
-- Description: 各数据库大小
-- Threshold: INFO only
-- Compatible: GP 7+
SELECT
    datname,
    pg_size_pretty(pg_database_size(datname)) AS size,
    pg_database_size(datname) AS size_bytes
FROM pg_database
WHERE datallowconn
ORDER BY size_bytes DESC;
