# Greenplum 巡检脚本说明

## 检查项清单

### 01_cluster_health（集群健康）

| 检查项 | 说明 | WARNING | CRITICAL |
|--------|------|---------|----------|
| segment_status | Segment 存活状态 | 1 down | > 1 down |
| segment_preferred_role | Segment 是否在 preferred role | > 0 not preferred | > 2 not preferred |
| xid_wraparound_risk | 事务 ID 回卷风险 | age > 5 亿 | age > 10 亿 |
| catalog_consistency | 系统目录一致性 | — | 存在异常 |
| critical_settings | 关键参数检查 | — | 关键参数异常 |

### 02_connections（连接与锁）

| 检查项 | 说明 | WARNING | CRITICAL |
|--------|------|---------|----------|
| connection_summary | 连接数统计 | > 70% | > 85% |
| long_transactions | 长事务 | > 5 min | > 30 min |
| idle_in_transaction | 空闲事务 | > 1 min | > 5 min |
| blocking_locks | 锁等待 | 存在 | 链式阻塞 |
| resource_group_usage | Resource Group 使用率 | CPU > 80% | CPU > 95% |

### 03_performance（性能）

| 检查项 | 说明 | WARNING | CRITICAL |
|--------|------|---------|----------|
| data_skew | 数据倾斜 | 系数 > 0.1 | 系数 > 0.3 |
| query_spill | Spill to disk | 存在 | 频繁 |
| cache_hit_ratio | 缓存命中率 | < 95% | < 90% |
| temp_files | 临时文件 | > 1GB | > 10GB |
| active_queries | 活跃查询 | — | — |

### 04_maintenance（维护）

| 检查项 | 说明 | WARNING | CRITICAL |
|--------|------|---------|----------|
| table_bloat | 表膨胀 | > 30% | > 50% |
| vacuum_needed | 需要 VACUUM | dead_tup > 10% | dead_tup > 30% |
| analyze_needed | 需要 ANALYZE | 缺失统计 | — |
| ao_compaction_needed | AO 表 compaction | 隐藏行 > 20% | 隐藏行 > 50% |
| orphan_temp_schemas | 孤立临时 schema | 存在 | — |

### 05_storage（存储）

| 检查项 | 说明 | WARNING | CRITICAL |
|--------|------|---------|----------|
| database_size | 数据库大小 | — | — |
| table_size_top | Top 20 大表 | — | — |
| schema_size | Schema 大小 | — | — |
| disk_usage_per_segment | Segment 磁盘均衡 | 偏差 > 15% | 偏差 > 30% |

### 06_replication（复制）

| 检查项 | 说明 | WARNING | CRITICAL |
|--------|------|---------|----------|
| mirror_status | Mirror 状态 | not synced | down |
| replication_lag | 复制延迟 | > 100MB | > 1GB |
| standby_master_status | Standby Master | not synced | down |
| wal_sync | WAL 同步状态 | — | 异常 |

## 添加自定义检查

1. 在对应目录下创建 `.sql` 文件
2. 顶部添加注释头（Check / Description / Threshold / Compatible）
3. SQL 只使用 SELECT，不修改数据
4. 关键指标用 CASE WHEN 输出 OK/WARNING/CRITICAL 状态
5. 重新运行 `gpcheck.sh` 即可自动包含
