#!/bin/bash

###############################################################################
# 局域网访问配置脚本
# 用途: 配置防火墙和网络，允许局域网内其他设备访问
# 执行: sudo bash scripts/configure-lan-access.sh
###############################################################################

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "=========================================="
echo "  局域网访问配置"
echo "=========================================="
echo ""

# 获取服务器IP
SERVER_IP=$(hostname -I | awk '{print $1}')
if [ -z "$SERVER_IP" ]; then
    SERVER_IP=$(ip addr show | grep 'inet ' | grep -v '127.0.0.1' | awk '{print $2}' | cut -d/ -f1 | head -n1)
fi

echo -e "${BLUE}[INFO]${NC} 服务器IP地址: $SERVER_IP"
echo ""

# 检查Docker容器状态
echo -e "${BLUE}[INFO]${NC} 检查服务状态..."
if docker ps | grep -q "suyuan-api"; then
    echo -e "${GREEN}[✓]${NC} API服务正在运行"
else
    echo -e "${YELLOW}[!]${NC} API服务未运行，请先执行部署"
    exit 1
fi
echo ""

# 配置防火墙
echo -e "${BLUE}[INFO]${NC} 配置防火墙..."

# 检查firewalld
if command -v firewall-cmd &> /dev/null; then
    echo -e "${BLUE}[INFO]${NC} 检测到firewalld..."
    
    # 开放8080端口
    sudo firewall-cmd --permanent --add-port=8080/tcp
    
    # 如果安装了Nginx，也开放80和443
    if docker ps | grep -q "suyuan-nginx"; then
        sudo firewall-cmd --permanent --add-port=80/tcp
        sudo firewall-cmd --permanent --add-port=443/tcp
    fi
    
    # 重载配置
    sudo firewall-cmd --reload
    
    echo -e "${GREEN}[✓]${NC} firewalld配置完成"
    
# 检查ufw (Ubuntu)
elif command -v ufw &> /dev/null; then
    echo -e "${BLUE}[INFO]${NC} 检测到ufw..."
    
    # 开放8080端口
    sudo ufw allow 8080/tcp
    
    # 如果安装了Nginx
    if docker ps | grep -q "suyuan-nginx"; then
        sudo ufw allow 80/tcp
        sudo ufw allow 443/tcp
    fi
    
    echo -e "${GREEN}[✓]${NC} ufw配置完成"
    
# 检查iptables
elif command -v iptables &> /dev/null; then
    echo -e "${BLUE}[INFO]${NC} 使用iptables..."
    
    # 开放8080端口
    sudo iptables -I INPUT -p tcp --dport 8080 -j ACCEPT
    sudo iptables -I INPUT -p tcp --dport 3306 -j DROP  # 禁止外部访问MySQL
    
    # 保存规则（如果有iptables-persistent）
    if command -v netfilter-persistent &> /dev/null; then
        sudo netfilter-persistent save
    fi
    
    echo -e "${GREEN}[✓]${NC} iptables配置完成"
else
    echo -e "${YELLOW}[!]${NC} 未检测到防火墙工具，请手动配置"
fi

echo ""

# 显示访问信息
echo "=========================================="
echo -e "${GREEN}  ✓ 配置完成!${NC}"
echo "=========================================="
echo ""
echo "局域网访问地址:"
echo -e "  ${BLUE}API接口:${NC} http://$SERVER_IP:8080"
echo -e "  ${BLUE}健康检查:${NC} http://$SERVER_IP:8080/health"
echo ""
echo "测试连接:"
echo "  curl http://$SERVER_IP:8080/health"
echo ""
echo "微信小程序配置:"
echo "  在微信公众平台配置服务器域名:"
echo "  https://$SERVER_IP (需要HTTPS)"
echo "  或者开发阶段使用:http://$SERVER_IP:8080"
echo ""
echo "注意事项:"
echo "  1. 确保客户端和服务器在同一局域网"
echo "  2. 路由器可能需要配置端口转发(外网访问)"
echo "  3. 生产环境建议配置HTTPS"
echo "  4. MySQL端口(3306)已禁止外部访问"
echo ""

# 测试API可访问性
echo -e "${BLUE}[INFO]${NC} 测试API访问..."
if curl -s http://localhost:8080/health | grep -q "healthy"; then
    echo -e "${GREEN}[✓]${NC} API服务正常"
else
    echo -e "${YELLOW}[!]${NC} API服务可能有问题，请检查日志"
    docker logs suyuan-api --tail 20
fi
echo ""
