#!/bin/bash

###############################################################################
# Go语言安装脚本
# 用途: 在Ubuntu/CentOS上安装Go
# 执行: sudo bash scripts/install-go.sh [version]
# 示例: 
#   sudo bash scripts/install-go.sh          # 安装最新版本
#   sudo bash scripts/install-go.sh 1.21.0   # 安装指定版本
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# 默认Go版本
GO_VERSION=${1:-"1.21.13"}
GO_URL="https://golang.google.cn/dl/go${GO_VERSION}.linux-amd64.tar.gz"

echo ""
echo "=========================================="
echo "  Go语言安装"
echo "=========================================="
echo "  版本: $GO_VERSION"
echo "  下载源: golang.google.cn (国内加速)"
echo "=========================================="
echo ""

# 检查是否已安装
if command -v go &> /dev/null; then
    CURRENT_VERSION=$(go version | awk '{print $3}')
    echo -e "${YELLOW}[警告]${NC} Go已安装: $CURRENT_VERSION"
    read -p "是否重新安装? (y/n): " REINSTALL
    if [ "$REINSTALL" != "y" ]; then
        echo "安装取消"
        exit 0
    fi
    # 卸载旧版本
    echo -e "${BLUE}[INFO]${NC} 卸载旧版本..."
    sudo rm -rf /usr/local/go
fi

# 下载Go
echo -e "${BLUE}[INFO]${NC} 下载Go ${GO_VERSION}..."
wget -q --show-progress "$GO_URL" -O /tmp/go.tar.gz

if [ $? -ne 0 ]; then
    echo -e "${RED}[错误]${NC} 下载失败，尝试备用源..."
    GO_URL="https://dl.google.com/go/go${GO_VERSION}.linux-amd64.tar.gz"
    wget -q --show-progress "$GO_URL" -O /tmp/go.tar.gz
fi

# 解压到/usr/local
echo -e "${BLUE}[INFO]${NC} 安装Go..."
sudo tar -C /usr/local -xzf /tmp/go.tar.gz

# 清理临时文件
rm -f /tmp/go.tar.gz

# 配置环境变量
echo -e "${BLUE}[INFO]${NC} 配置环境变量..."

# 添加到profile
if ! grep -q "export GOROOT" ~/.bashrc; then
    cat >> ~/.bashrc << 'EOF'

# Go语言环境配置
export GOROOT=/usr/local/go
export GOPATH=$HOME/go
export PATH=$PATH:$GOROOT/bin:$GOPATH/bin
EOF
    echo -e "${GREEN}[✓]${NC} 已添加到 ~/.bashrc"
fi

# 立即生效
export GOROOT=/usr/local/go
export GOPATH=$HOME/go
export PATH=$PATH:$GOROOT/bin:$GOPATH/bin

# 创建GOPATH目录
mkdir -p $GOPATH/{src,pkg,bin}

# 验证安装
echo ""
echo -e "${BLUE}[INFO]${NC} 验证安装..."
go version

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo -e "${GREEN}  ✓ Go安装成功!${NC}"
    echo "=========================================="
    echo ""
    echo "Go信息:"
    echo "  版本: $(go version)"
    echo "  路径: $GOROOT"
    echo "  工作区: $GOPATH"
    echo ""
    echo "配置Go模块代理（国内加速）:"
    echo "  go env -w GOPROXY=https://goproxy.cn,direct"
    echo "  go env -w GO111MODULE=on"
    echo ""
    echo "测试Go:"
    echo "  go version"
    echo "  go env"
    echo ""
else
    echo -e "${RED}[✗]${NC} Go安装失败"
    exit 1
fi
