#!/bin/bash

echo "=========================================="
echo "  产品溯源系统 - Docker生产环境部署"
echo "=========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}错误: Docker未安装${NC}"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}错误: Docker Compose未安装${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker环境检查通过${NC}"
echo ""

# 创建必要目录
echo "[1/6] 创建必要目录..."
mkdir -p uploads logs nginx/ssl mysql/conf.d
echo -e "${GREEN}✓ 目录创建完成${NC}"
echo ""

# 检查配置文件
echo "[2/6] 检查配置文件..."
if [ ! -f "configs/config.yaml" ]; then
    echo -e "${RED}错误: configs/config.yaml 不存在${NC}"
    exit 1
fi

if [ ! -f "docker-compose.prod.yml" ]; then
    echo -e "${RED}错误: docker-compose.prod.yml 不存在${NC}"
    exit 1
fi
echo -e "${GREEN}✓ 配置文件检查通过${NC}"
echo ""

# 停止旧容器
echo "[3/6] 停止旧服务..."
docker-compose -f docker-compose.prod.yml down 2>/dev/null
echo -e "${GREEN}✓ 旧服务已停止${NC}"
echo ""

# 构建镜像
echo "[4/6] 构建Docker镜像..."
docker-compose -f docker-compose.prod.yml build --no-cache
if [ $? -ne 0 ]; then
    echo -e "${RED}错误: 镜像构建失败${NC}"
    exit 1
fi
echo -e "${GREEN}✓ 镜像构建完成${NC}"
echo ""

# 启动服务
echo "[5/6] 启动服务..."
docker-compose -f docker-compose.prod.yml up -d
if [ $? -ne 0 ]; then
    echo -e "${RED}错误: 服务启动失败${NC}"
    exit 1
fi
echo -e "${GREEN}✓ 服务启动完成${NC}"
echo ""

# 等待服务就绪
echo "[6/6] 等待服务就绪..."
sleep 10

# 检查服务状态
echo ""
echo "检查服务状态:"
docker-compose -f docker-compose.prod.yml ps
echo ""

# 查看日志
echo "最新日志 (最后20行):"
echo "--- API服务日志 ---"
docker-compose -f docker-compose.prod.yml logs --tail=20 api
echo ""
echo "--- MySQL服务日志 ---"
docker-compose -f docker-compose.prod.yml logs --tail=20 mysql
echo ""

echo -e "${GREEN}=========================================="
echo "  部署完成!"
echo "==========================================${NC}"
echo ""
echo "服务访问地址:"
echo "  - API服务: http://localhost:8080"
echo "  - 健康检查: http://localhost:8080/health"
echo ""
echo "常用命令:"
echo "  查看日志:     docker-compose -f docker-compose.prod.yml logs -f"
echo "  重启服务:     docker-compose -f docker-compose.prod.yml restart"
echo "  停止服务:     docker-compose -f docker-compose.prod.yml down"
echo "  查看状态:     docker-compose -f docker-compose.prod.yml ps"
echo ""
echo "注意事项:"
echo "  1. 请确保 configs/config.yaml 配置正确"
echo "  2. 微信小程序需配置服务器域名"
echo "  3. 生产环境建议启用HTTPS(使用Nginx)"
echo ""
