#!/bin/bash

###############################################################################
# 产品溯源系统 - 数据库备份脚本
# 用途: 备份MySQL数据库到本地文件
# 执行: bash backup.sh [保留天数]
# 示例: bash backup.sh 7  (保留7天的备份)
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 配置
BACKUP_DIR="/home/suyuan/backups"
DB_CONTAINER="suyuan-mysql"
DB_USER="root"
DB_PASS="Suyuan@2026"
DB_NAME="suyuan"
RETENTION_DAYS=${1:-7}  # 默认保留7天

# 创建备份目录
mkdir -p $BACKUP_DIR

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  数据库备份${NC}"
echo -e "${GREEN}  时间: $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 生成备份文件名
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/suyuan_backup_$TIMESTAMP.sql.gz"

echo -e "${YELLOW}[1/3] 开始备份数据库...${NC}"

# 执行备份(压缩)
docker exec $DB_CONTAINER mysqldump \
    -u$DB_USER \
    -p$DB_PASS \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    $DB_NAME | gzip > $BACKUP_FILE

if [ $? -eq 0 ]; then
    BACKUP_SIZE=$(du -h $BACKUP_FILE | cut -f1)
    echo -e "${GREEN}✓ 备份成功: $BACKUP_FILE${NC}"
    echo -e "  文件大小: $BACKUP_SIZE"
else
    echo -e "${RED}✗ 备份失败${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}[2/3] 清理旧备份(保留${RETENTION_DAYS}天)...${NC}"

# 删除超过保留天数的备份
DELETED_COUNT=0
while IFS= read -r -d '' file; do
    rm -f "$file"
    DELETED_COUNT=$((DELETED_COUNT + 1))
    echo "  已删除: $(basename $file)"
done < <(find $BACKUP_DIR -name "suyuan_backup_*.sql.gz" -mtime +$RETENTION_DAYS -print0)

if [ $DELETED_COUNT -eq 0 ]; then
    echo "  没有需要清理的备份"
else
    echo -e "${GREEN}✓ 已删除 $DELETED_COUNT 个旧备份${NC}"
fi

echo ""
echo -e "${YELLOW}[3/3] 备份统计...${NC}"

# 统计备份信息
TOTAL_BACKUPS=$(ls -1 $BACKUP_DIR/suyuan_backup_*.sql.gz 2>/dev/null | wc -l)
TOTAL_SIZE=$(du -sh $BACKUP_DIR | cut -f1)

echo "  备份总数: $TOTAL_BACKUPS"
echo "  总大小: $TOTAL_SIZE"
echo "  保留策略: ${RETENTION_DAYS}天"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  备份完成!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "备份文件: $BACKUP_FILE"
echo ""
echo "恢复命令:"
echo "  gunzip -c $BACKUP_FILE | docker exec -i $DB_CONTAINER mysql -u$DB_USER -p$DB_PASS $DB_NAME"
echo ""

