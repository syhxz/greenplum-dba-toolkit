-- Check: replication_lag
-- Description: 复制延迟
-- Threshold: WARNING > 100MB, CRITICAL > 1GB
-- Compatible: GP 7+
SELECT
    application_name,
    client_addr,
    state,
    sent_lsn,
    replay_lsn,
    pg_wal_lsn_diff(sent_lsn, replay_lsn) AS lag_bytes,
    pg_size_pretty(pg_wal_lsn_diff(sent_lsn, replay_lsn)) AS lag_pretty,
    CASE
        WHEN pg_wal_lsn_diff(sent_lsn, replay_lsn) > 1073741824 THEN 'CRITICAL'
        WHEN pg_wal_lsn_diff(sent_lsn, replay_lsn) > 104857600 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_stat_replication
ORDER BY lag_bytes DESC;
