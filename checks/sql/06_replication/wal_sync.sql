-- Check: wal_sync
-- Description: WAL 同步状态
-- Threshold: CRITICAL = 异步状态异常
-- Compatible: GP 7+
SELECT
    application_name,
    client_addr,
    state,
    sync_state,
    CASE
        WHEN state != 'streaming' THEN 'CRITICAL'
        WHEN sync_state = 'async' THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_replication
ORDER BY application_name;
