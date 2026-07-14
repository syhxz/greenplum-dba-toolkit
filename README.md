# Greenplum DBA Toolkit

> Greenplum 7 数据库规范 Skills + 巡检脚本工具包

## 快速开始

```bash
# 1. 解压/克隆
unzip greenplum-dba-toolkit.zip
cd greenplum-dba-toolkit/checks

# 2. 配置连接（或使用环境变量 PGHOST/PGPORT/PGUSER/PGDATABASE）
export PGHOST=coordinator-host
export PGPORT=5432
export PGUSER=gpadmin
export PGDATABASE=postgres

# 3. 运行巡检
chmod +x gpcheck.sh
./gpcheck.sh
```

## 目录结构

```
greenplum-dba-toolkit/
├── README.md                    本文件
├── skills/
│   └── greenplum_best_practices.md   GP 7 规范 Skill（29 KB）
├── checks/
│   ├── README.md                巡检项说明 + 告警阈值
│   ├── gpcheck.sh               一键巡检主脚本
│   └── sql/
│       ├── 01_cluster_health/   集群健康（5 项）
│       ├── 02_connections/      连接与锁（5 项）
│       ├── 03_performance/      性能（5 项）
│       ├── 04_maintenance/      维护（5 项）
│       ├── 05_storage/          存储（4 项）
│       └── 06_replication/      复制（4 项）
└── .kiro/rules/greenplum.md     Kiro 集成
```

## 巡检脚本使用

```bash
# 完整巡检（表格输出）
./gpcheck.sh

# Markdown 报告
./gpcheck.sh --format markdown > report.md

# 只检查集群健康
./gpcheck.sh --check 01_cluster_health

# 指定连接
./gpcheck.sh --host mdw --port 5432 --user gpadmin --dbname postgres
```

## 智能体集成

| 智能体 | 集成方式 |
|--------|---------|
| **Kiro** | 将 `.kiro/` 目录放入项目根目录 |
| **Claude Code** | 将 `skills/greenplum_best_practices.md` 加入 CLAUDE.md 或 docs/ |
| **Amazon Quick** | 已创建 Greenplum DBA agent，可直接使用 |

## 告警阈值

| 指标 | Warning | Critical |
|------|---------|----------|
| Segment down | 1 | > 1 |
| Segment not preferred | > 0 | > 2 |
| 数据倾斜系数 | > 0.1 | > 0.3 |
| 连接使用率 | > 70% | > 85% |
| 事务 ID 年龄 | > 5 亿 | > 10 亿 |
| AO 隐藏行比例 | > 20% | > 50% |
| 磁盘使用率 | > 70% | > 85% |
| Resource Group CPU | > 80% | > 95% |
| 缓存命中率 | < 95% | < 90% |
| 复制延迟 | > 100MB | > 1GB |

## 自定义告警阈值

修改各 SQL 文件中的 CASE WHEN 条件即可。例如修改数据倾斜阈值：

```sql
-- checks/sql/03_performance/data_skew.sql
CASE
    WHEN skccoeff > 0.3 THEN 'CRITICAL'  -- 修改此处
    WHEN skccoeff > 0.1 THEN 'WARNING'   -- 修改此处
    ELSE 'OK'
END AS status
```
