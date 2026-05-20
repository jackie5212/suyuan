#!/bin/bash

echo "========================================"
echo "  产品溯源系统 - 快速启动脚本"
echo "========================================"
echo ""

echo "[1/3] 检查Go环境..."
if ! command -v go &> /dev/null; then
    echo "错误: 未检测到Go环境，请先安装Go 1.21+"
    exit 1
fi
echo "✓ Go环境正常"

echo ""
echo "[2/3] 下载依赖..."
go mod download
echo "✓ 依赖下载完成"

echo ""
echo "[3/3] 启动服务..."
echo ""
echo "提示: 请确保MySQL数据库已启动并配置正确"
echo "配置文件: configs/config.yaml"
echo ""

cd cmd/server
go run main.go
