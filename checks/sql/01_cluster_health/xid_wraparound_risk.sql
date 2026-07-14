-- Check: xid_wraparound_risk
-- Description: 事务 ID 回卷风险检测
-- Threshold: WARNING age > 500000000, CRITICAL age > 1000000000
-- Compatible: GP 7+
SELECT
    datname,
    age(datfrozenxid) AS xid_age,
    ROUND(age(datfrozenxid)::numeric / 2147483647 * 100, 2) AS pct_used,
    CASE
        WHEN age(datfrozenxid) > 1000000000 THEN 'CRITICAL'
        WHEN age(datfrozenxid) > 500000000 THEN 'WARNING'
        ELSE 'OK'
    END AS check_status
FROM pg_database
WHERE datallowconn
ORDER BY xid_age DESC;
