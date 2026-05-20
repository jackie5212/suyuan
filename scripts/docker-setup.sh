#!/bin/bash

###############################################################################
# Docker安装脚本 - 使用国内镜像源
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Docker安装 - 使用国内镜像源${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 检查是否已安装
if command -v docker &> /dev/null; then
    echo -e "${GREEN}✓ Docker已安装: $(docker --version)${NC}"
    exit 0
fi

echo -e "${YELLOW}[1/5] 更新系统包...${NC}"
sudo apt-get update
sudo apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

echo -e "${YELLOW}[2/5] 添加Docker GPG密钥（使用阿里云镜像）...${NC}"
curl -fsSL https://mirrors.aliyun.com/docker-ce/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo -e "${YELLOW}[3/5] 添加Docker仓库（使用阿里云镜像）...${NC}"
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://mirrors.aliyun.com/docker-ce/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

echo -e "${YELLOW}[4/5] 安装Docker Engine...${NC}"
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

echo -e "${YELLOW}[5/5] 启动Docker服务...${NC}"
sudo systemctl enable docker
sudo systemctl start docker

# 验证安装
echo ""
echo -e "${GREEN}验证安装...${NC}"
docker --version
docker compose version

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  ✓ Docker安装成功!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "测试Docker:"
echo "  docker run hello-world"
echo ""
echo "配置用户权限:"
echo "  sudo usermod -aG docker $USER"
echo "  然后重新登录"
echo ""