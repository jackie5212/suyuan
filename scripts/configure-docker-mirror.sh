#!/bin/bash

###############################################################################
# Docker镜像加速器配置脚本
# 用途: 配置国内镜像源，解决Docker Hub访问慢的问题
# 执行: sudo bash scripts/configure-docker-mirror.sh
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "=========================================="
echo "  Docker镜像加速器配置"
echo "=========================================="
echo ""

# 检查是否以root权限运行
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}[错误]${NC} 请使用 sudo 运行此脚本"
    echo "  sudo bash $0"
    exit 1
fi

# 检查Docker是否安装
if ! command -v docker &> /dev/null; then
    echo -e "${RED}[错误]${NC} Docker未安装"
    exit 1
fi

echo -e "${BLUE}[INFO]${NC} 当前Docker版本: $(docker --version)"
echo ""

# 备份原有配置
DOCKER_CONFIG="/etc/docker/daemon.json"
if [ -f "$DOCKER_CONFIG" ]; then
    BACKUP_FILE="${DOCKER_CONFIG}.bak.$(date +%Y%m%d%H%M%S)"
    echo -e "${YELLOW}[警告]${NC} 发现现有配置文件，正在备份..."
    cp "$DOCKER_CONFIG" "$BACKUP_FILE"
    echo -e "${GREEN}[✓]${NC} 已备份到: $BACKUP_FILE"
    echo ""
fi

# 创建配置目录
echo -e "${BLUE}[INFO]${NC} 创建Docker配置目录..."
mkdir -p /etc/docker

# 写入新的配置
echo -e "${BLUE}[INFO]${NC} 配置镜像加速器..."
cat > "$DOCKER_CONFIG" <<-'EOF'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://dockerproxy.com",
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.ccs.tencentyun.com"
  ]
}
EOF

echo -e "${GREEN}[✓]${NC} 配置文件已更新: $DOCKER_CONFIG"
echo ""

# 显示配置内容
echo -e "${BLUE}[INFO]${NC} 当前配置:"
cat "$DOCKER_CONFIG"
echo ""

# 重启Docker服务
echo -e "${BLUE}[INFO]${NC} 重启Docker服务..."
systemctl daemon-reload
systemctl restart docker

if [ $? -eq 0 ]; then
    echo -e "${GREEN}[✓]${NC} Docker服务重启成功"
else
    echo -e "${RED}[✗]${NC} Docker服务重启失败"
    exit 1
fi
echo ""

# 等待Docker启动
echo -e "${BLUE}[INFO]${NC} 等待Docker服务启动..."
sleep 3

# 验证配置
echo -e "${BLUE}[INFO]${NC} 验证配置..."
if docker info | grep -q "Registry Mirrors"; then
    echo -e "${GREEN}[✓]${NC} 镜像加速器配置成功"
    echo ""
    echo -e "${BLUE}[INFO]${NC} 已配置的镜像源:"
    docker info | grep -A 5 "Registry Mirrors"
else
    echo -e "${YELLOW}[!]${NC} 配置可能未生效，请手动检查"
fi
echo ""

# 测试拉取镜像
echo -e "${BLUE}[INFO]${NC} 测试拉取基础镜像..."
echo -e "${BLUE}[INFO]${NC} 正在拉取 alpine:latest (小镜像用于测试)..."
if docker pull alpine:latest &>/dev/null; then
    echo -e "${GREEN}[✓]${NC} 测试成功！镜像加速器工作正常"
else
    echo -e "${YELLOW}[!]${NC} 测试失败，可能需要尝试其他镜像源"
fi
echo ""

# 完成提示
echo "=========================================="
echo -e "${GREEN}  ✓ 配置完成!${NC}"
echo "=========================================="
echo ""
echo "现在可以重新运行部署脚本:"
echo "  cd /home/suyuan"
echo "  bash deploy-full.sh"
echo ""
echo "注意事项:"
echo "  1. 如果仍然下载慢，可以尝试更换其他镜像源"
echo "  2. 查看Docker日志: journalctl -u docker.service -f"
echo "  3. 恢复备份配置: sudo cp ${DOCKER_CONFIG}.bak.* ${DOCKER_CONFIG}"
echo ""
