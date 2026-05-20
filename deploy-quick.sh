#!/bin/bash

###############################################################################
# 产品溯源系统 - 快速部署脚本(简化版)
# 用途: 快速重新部署,适合日常更新
# 执行: bash deploy-quick.sh
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  快速部署 - $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

COMPOSE_FILE="docker-compose.prod.yml"

# 1. 停止旧服务
echo -e "${YELLOW}[1/4] 停止旧服务...${NC}"
docker-compose -f $COMPOSE_FILE down 2>/dev/null || true
echo -e "${GREEN}✓ 完成${NC}"

# 2. 构建新镜像
echo -e "${YELLOW}[2/4] 构建镜像...${NC}"
docker-compose -f $COMPOSE_FILE build --no-cache
echo -e "${GREEN}✓ 完成${NC}"

# 3. 启动服务
echo -e "${YELLOW}[3/4] 启动服务...${NC}"
docker-compose -f $COMPOSE_FILE up -d
echo -e "${GREEN}✓ 完成${NC}"

# 4. 等待并检查
echo -e "${YELLOW}[4/4] 健康检查...${NC}"
sleep 15

if curl -s http://localhost:8080/health | grep -q "healthy"; then
    echo -e "${GREEN}✓ API服务正常${NC}"
else
    echo -e "${YELLOW}! API服务可能还在启动${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  快速部署完成!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "查看日志: docker-compose -f $COMPOSE_FILE logs -f"
echo ""
