#!/bin/bash

###############################################################################
# 产品溯源系统 - 健康检查脚本
# 用途: 全面检查系统运行状态
# 执行: bash health-check.sh
###############################################################################

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

COMPOSE_FILE="docker-compose.prod.yml"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  系统健康检查${NC}"
echo -e "${BLUE}  时间: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

ERRORS=0
WARNINGS=0

check_pass() {
    echo -e "  ${GREEN}✓ $1${NC}"
}

check_warn() {
    echo -e "  ${YELLOW}! $1${NC}"
    WARNINGS=$((WARNINGS + 1))
}

check_fail() {
    echo -e "  ${RED}✗ $1${NC}"
    ERRORS=$((ERRORS + 1))
}

# 1. Docker服务检查
echo -e "${BLUE}[1/8] Docker服务检查${NC}"
if systemctl is-active --quiet docker; then
    check_pass "Docker服务运行正常"
else
    check_fail "Docker服务未运行"
fi

# 2. 容器状态检查
echo ""
echo -e "${BLUE}[2/8] 容器状态检查${NC}"
for container in suyuan-mysql suyuan-api; do
    if docker ps | grep -q $container; then
        STATUS=$(docker inspect -f '{{.State.Health.Status}}' $container 2>/dev/null || echo "running")
        if [ "$STATUS" = "healthy" ]; then
            check_pass "$container: 健康"
        else
            check_warn "$container: 状态=$STATUS"
        fi
    else
        check_fail "$container: 未运行"
    fi
done

# 3. API服务检查
echo ""
echo -e "${BLUE}[3/8] API服务检查${NC}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/health 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    check_pass "API响应正常 (HTTP $HTTP_CODE)"
else
    check_fail "API响应异常 (HTTP $HTTP_CODE)"
fi

# 4. MySQL连接检查
echo ""
echo -e "${BLUE}[4/8] MySQL数据库检查${NC}"
if docker exec suyuan-mysql mysqladmin ping -h localhost &>/dev/null; then
    check_pass "MySQL连接正常"
    
    # 检查数据库大小
    DB_SIZE=$(docker exec suyuan-mysql mysql -u root -pSuyuan@2026 -e "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size_MB' FROM information_schema.tables WHERE table_schema='suyuan';" 2>/dev/null | tail -1)
    check_pass "数据库大小: ${DB_SIZE}MB"
else
    check_fail "MySQL连接失败"
fi

# 5. 磁盘空间检查
echo ""
echo -e "${BLUE}[5/8] 磁盘空间检查${NC}"
DISK_USAGE=$(df -h /home | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -lt 80 ]; then
    check_pass "磁盘使用率: ${DISK_USAGE}%"
elif [ "$DISK_USAGE" -lt 90 ]; then
    check_warn "磁盘使用率较高: ${DISK_USAGE}%"
else
    check_fail "磁盘使用率过高: ${DISK_USAGE}%"
fi

# 6. 内存使用检查
echo ""
echo -e "${BLUE}[6/8] 内存使用检查${NC}"
MEMORY_USAGE=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100}')
if [ "$MEMORY_USAGE" -lt 80 ]; then
    check_pass "内存使用率: ${MEMORY_USAGE}%"
elif [ "$MEMORY_USAGE" -lt 90 ]; then
    check_warn "内存使用率较高: ${MEMORY_USAGE}%"
else
    check_fail "内存使用率过高: ${MEMORY_USAGE}%"
fi

# 7. 备份检查
echo ""
echo -e "${BLUE}[7/8] 备份检查${NC}"
LATEST_BACKUP=$(ls -t /home/suyuan/backups/suyuan_backup_*.sql.gz 2>/dev/null | head -1)
if [ -n "$LATEST_BACKUP" ]; then
    BACKUP_TIME=$(stat -c %Y "$LATEST_BACKUP")
    CURRENT_TIME=$(date +%s)
    HOURS_SINCE_BACKUP=$(( (CURRENT_TIME - BACKUP_TIME) / 3600 ))
    
    if [ $HOURS_SINCE_BACKUP -lt 24 ]; then
        check_pass "最新备份: $(basename $LATEST_BACKUP) (${HOURS_SINCE_BACKUP}小时前)"
    elif [ $HOURS_SINCE_BACKUP -lt 48 ]; then
        check_warn "备份较旧: ${HOURS_SINCE_BACKUP}小时前"
    else
        check_fail "备份过旧: ${HOURS_SINCE_BACKUP}小时前"
    fi
    
    BACKUP_COUNT=$(ls -1 /home/suyuan/backups/suyuan_backup_*.sql.gz 2>/dev/null | wc -l)
    check_pass "备份总数: $BACKUP_COUNT"
else
    check_fail "没有找到备份文件"
fi

# 8. 日志文件大小检查
echo ""
echo -e "${BLUE}[8/8] 日志文件检查${NC}"
LOG_SIZE=$(du -sh /home/suyuan/logs 2>/dev/null | cut -f1 || echo "0")
check_pass "日志目录大小: $LOG_SIZE"

# 总结
echo ""
echo "=========================================="
echo "  检查结果汇总"
echo "=========================================="
echo ""

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ 所有检查通过! 系统运行正常${NC}"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}! 发现 $WARNINGS 个警告,建议检查${NC}"
else
    echo -e "${RED}✗ 发现 $ERRORS 个错误,需要立即处理!${NC}"
fi

echo ""
echo "统计:"
echo "  错误: $ERRORS"
echo "  警告: $WARNINGS"
echo ""

if [ $ERRORS -gt 0 ]; then
    echo -e "${RED}建议操作:${NC}"
    echo "  1. 查看错误日志: docker-compose logs -f"
    echo "  2. 重启故障服务: docker-compose restart <service>"
    echo "  3. 检查系统资源: docker stats"
    echo ""
    exit 1
fi
