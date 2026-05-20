#!/bin/bash

###############################################################################
# 产品溯源系统 - 数据库恢复脚本
# 用途: 从备份文件恢复MySQL数据库
# 执行: bash restore.sh <备份文件路径>
# 示例: bash restore.sh /home/suyuan/backups/suyuan_backup_20260519_120000.sql.gz
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 配置
DB_CONTAINER="suyuan-mysql"
DB_USER="root"
DB_PASS="Suyuan@2026"
DB_NAME="suyuan"

echo -e "${RED}========================================${NC}"
echo -e "${RED}  ⚠️  警告: 数据库恢复操作${NC}"
echo -e "${RED}  这将覆盖当前数据库!${NC}"
echo -e "${RED}========================================${NC}"
echo ""

# 检查参数
if [ -z "$1" ]; then
    echo -e "${RED}错误: 请指定备份文件路径${NC}"
    echo "用法: bash restore.sh <备份文件>"
    echo ""
    echo "可用的备份文件:"
    ls -lh /home/suyuan/backups/suyuan_backup_*.sql.gz 2>/dev/null || echo "  没有找到备份文件"
    exit 1
fi

BACKUP_FILE=$1

# 检查文件是否存在
if [ ! -f "$BACKUP_FILE" ]; then
    echo -e "${RED}错误: 备份文件不存在: $BACKUP_FILE${NC}"
    exit 1
fi

echo "备份文件: $BACKUP_FILE"
echo "文件大小: $(du -h $BACKUP_FILE | cut -f1)"
echo ""

# 确认操作
read -p "确定要恢复数据库吗? 这将覆盖所有现有数据! (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    echo -e "${YELLOW}操作已取消${NC}"
    exit 0
fi

echo ""
echo -e "${YELLOW}[1/3] 停止API服务...${NC}"
docker-compose -f docker-compose.prod.yml stop api 2>/dev/null || true
echo -e "${GREEN}✓ 完成${NC}"

echo ""
echo -e "${YELLOW}[2/3] 恢复数据库...${NC}"

# 解压并恢复
if [[ "$BACKUP_FILE" == *.gz ]]; then
    echo "检测到压缩文件,正在解压并恢复..."
    gunzip -c "$BACKUP_FILE" | docker exec -i $DB_CONTAINER mysql -u$DB_USER -p$DB_PASS $DB_NAME
else
    echo "直接恢复SQL文件..."
    docker exec -i $DB_CONTAINER mysql -u$DB_USER -p$DB_PASS $DB_NAME < "$BACKUP_FILE"
fi

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 数据库恢复成功${NC}"
else
    echo -e "${RED}✗ 数据库恢复失败${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}[3/3] 重启服务...${NC}"
docker-compose -f docker-compose.prod.yml restart api
echo -e "${GREEN}✓ 服务已重启${NC}"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ✓ 数据库恢复完成!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "提示:"
echo "  1. 请验证数据是否正确恢复"
echo "  2. 检查API服务是否正常运行"
echo "  3. 查看日志: docker-compose logs -f api"
echo ""
