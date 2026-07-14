#!/bin/bash
# ============================================================================
# gpcheck.sh - Greenplum 数据库一键巡检脚本
# 兼容 Greenplum 7（基于 PostgreSQL 14）
# ============================================================================

set -o pipefail

# 默认参数
HOST="${PGHOST:-localhost}"
PORT="${PGPORT:-5432}"
USER="${PGUSER:-gpadmin}"
DBNAME="${PGDATABASE:-postgres}"
FORMAT="table"
CHECK_CATEGORY=""
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SQL_DIR="${SCRIPT_DIR}/sql"

# 计数器
TOTAL_CHECKS=0
WARNING_COUNT=0
CRITICAL_COUNT=0

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        --host)     HOST="$2"; shift 2 ;;
        --port)     PORT="$2"; shift 2 ;;
        --user)     USER="$2"; shift 2 ;;
        --dbname)   DBNAME="$2"; shift 2 ;;
        --format)   FORMAT="$2"; shift 2 ;;
        --check)    CHECK_CATEGORY="$2"; shift 2 ;;
        --help|-h)
            echo "用法: gpcheck.sh [选项]"
            echo ""
            echo "选项:"
            echo "  --host HOST       Coordinator 主机 (默认: \$PGHOST 或 localhost)"
            echo "  --port PORT       端口 (默认: \$PGPORT 或 5432)"
            echo "  --user USER       用户 (默认: \$PGUSER 或 gpadmin)"
            echo "  --dbname DB       数据库 (默认: \$PGDATABASE 或 postgres)"
            echo "  --format FORMAT   输出格式: table|markdown (默认: table)"
            echo "  --check CATEGORY  只执行指定类别 (如: 01_cluster_health)"
            echo "  --help            显示帮助"
            exit 0
            ;;
        *) echo "未知参数: $1"; exit 1 ;;
    esac
done

# psql 连接参数
PSQL_OPTS="-h ${HOST} -p ${PORT} -U ${USER} -d ${DBNAME} -X --no-psqlrc"

# 测试连接
if ! psql ${PSQL_OPTS} -c "SELECT 1" &>/dev/null; then
    echo "错误: 无法连接到 Greenplum (${HOST}:${PORT}/${DBNAME})"
    exit 1
fi

# 获取集群信息
GP_VERSION=$(psql ${PSQL_OPTS} -t -A -c "SELECT version()" 2>/dev/null | head -1)

# 打印标题
print_header() {
    if [[ "$FORMAT" == "markdown" ]]; then
        echo ""
        echo "## $1"
        echo ""
    else
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "  $1"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    fi
}

# 执行 SQL 检查
run_check() {
    local sql_file="$1"
    local check_name=$(basename "$sql_file" .sql)
    local description=$(head -5 "$sql_file" | grep "^-- Description:" | sed 's/^-- Description: //')

    TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

    if [[ "$FORMAT" == "markdown" ]]; then
        echo "### ${check_name}"
        [[ -n "$description" ]] && echo "> $description"
        echo ""
        echo '```'
        psql ${PSQL_OPTS} --pset="footer=off" -f "$sql_file" 2>/dev/null
        echo '```'
        echo ""
    else
        echo "  ▶ ${check_name} ${description:+- $description}"
        psql ${PSQL_OPTS} -f "$sql_file" 2>/dev/null
    fi

    # 统计告警
    local result=$(psql ${PSQL_OPTS} -t -A -f "$sql_file" 2>/dev/null)
    if echo "$result" | grep -qi "CRITICAL"; then
        CRITICAL_COUNT=$((CRITICAL_COUNT + 1))
    elif echo "$result" | grep -qi "WARNING"; then
        WARNING_COUNT=$((WARNING_COUNT + 1))
    fi
}

# 主执行逻辑
if [[ "$FORMAT" == "markdown" ]]; then
    echo "# Greenplum 数据库巡检报告"
    echo ""
    echo "- **时间**: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "- **集群**: ${HOST}:${PORT}/${DBNAME}"
    echo "- **版本**: ${GP_VERSION}"
    echo ""
else
    echo "╔══════════════════════════════════════════════════╗"
    echo "║       Greenplum 数据库巡检报告                   ║"
    echo "╠══════════════════════════════════════════════════╣"
    echo "║ 时间: $(date '+%Y-%m-%d %H:%M:%S')              ║"
    echo "║ 集群: ${HOST}:${PORT}/${DBNAME}                 ║"
    echo "╚══════════════════════════════════════════════════╝"
fi

# 按目录顺序执行
for category_dir in $(ls -d ${SQL_DIR}/*/ 2>/dev/null | sort); do
    category=$(basename "$category_dir")

    # 如果指定了 --check，只执行匹配的目录
    if [[ -n "$CHECK_CATEGORY" && "$category" != *"$CHECK_CATEGORY"* ]]; then
        continue
    fi

    category_name=$(echo "$category" | sed 's/^[0-9]*_//' | tr '_' ' ')
    print_header "${category_name}"

    for sql_file in $(ls ${category_dir}/*.sql 2>/dev/null | sort); do
        run_check "$sql_file"
    done
done

# 汇总
if [[ "$FORMAT" == "markdown" ]]; then
    echo "---"
    echo ""
    echo "## 汇总"
    echo ""
    echo "| 指标 | 数量 |"
    echo "|------|------|"
    echo "| 总检查项 | ${TOTAL_CHECKS} |"
    echo "| WARNING | ${WARNING_COUNT} |"
    echo "| CRITICAL | ${CRITICAL_COUNT} |"
else
    echo ""
    echo "━━━━━━━━━━━━ 巡检汇总 ━━━━━━━━━━━━"
    echo "  总检查项:  ${TOTAL_CHECKS}"
    echo "  WARNING:   ${WARNING_COUNT}"
    echo "  CRITICAL:  ${CRITICAL_COUNT}"

    if [[ $CRITICAL_COUNT -gt 0 ]]; then
        echo "  ⚠️  存在严重问题，请立即处理！"
    elif [[ $WARNING_COUNT -gt 0 ]]; then
        echo "  ⚠️  存在告警，请关注。"
    else
        echo "  ✅ 所有检查通过。"
    fi
fi
