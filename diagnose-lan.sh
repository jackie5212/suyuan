#!/bin/bash

# 局域网访问问题快速诊断和修复脚本

echo "=========================================="
echo "  局域网访问问题诊断工具"
echo "=========================================="
echo ""

SERVER_IP=$(hostname -I | awk '{print $1}')
echo "📡 服务器IP: $SERVER_IP"
echo ""

# 1. 检查服务状态
echo "🔍 步骤1: 检查Docker服务状态"
if sudo docker compose ps 2>/dev/null | grep -q "suyuan-api"; then
    echo "   ✅ Docker容器正在运行"
    sudo docker compose ps --format "table {{.Name}}\t{{.Status}}"
else
    echo "   ❌ Docker容器未运行"
    echo "   正在启动服务..."
    cd /home/suyuan && sudo docker compose up -d
    sleep 5
fi
echo ""

# 2. 检查端口监听
echo "🔍 步骤2: 检查端口监听"
LISTEN_ADDR=$(sudo netstat -tlnp | grep ":8080" | awk '{print $4}')
echo "   监听地址: $LISTEN_ADDR"

if echo "$LISTEN_ADDR" | grep -q "0.0.0.0:8080"; then
    echo "   ✅ 正确：监听所有网络接口"
elif echo "$LISTEN_ADDR" | grep -q "127.0.0.1:8080"; then
    echo "   ❌ 错误：只监听本地回环地址"
    echo "   需要修改docker-compose.yml中的端口配置"
else
    echo "   ⚠️  未知状态"
fi
echo ""

# 3. 检查防火墙
echo "🔍 步骤3: 检查防火墙状态"

# 检查ufw
if command -v ufw &> /dev/null; then
    UFW_STATUS=$(sudo ufw status 2>/dev/null | head -1)
    echo "   UFW状态: $UFW_STATUS"
    
    if echo "$UFW_STATUS" | grep -qi "active"; then
        if sudo ufw status | grep -q "8080"; then
            echo "   ✅ 8080端口已开放"
        else
            echo "   ⚠️  8080端口未在UFW中开放"
            read -p "   是否添加规则？(y/n): " ADD_RULE
            if [ "$ADD_RULE" = "y" ]; then
                sudo ufw allow 8080/tcp
                echo "   ✅ 已添加规则"
            fi
        fi
    fi
fi

# 检查iptables
echo ""
echo "   iptables INPUT链策略:"
INPUT_POLICY=$(sudo iptables -L INPUT -n | head -1 | grep -o "policy [A-Z]*")
echo "   $INPUT_POLICY"

if echo "$INPUT_POLICY" | grep -q "ACCEPT"; then
    echo "   ✅ INPUT链允许所有连接"
elif echo "$INPUT_POLICY" | grep -q "DROP"; then
    echo "   ⚠️  INPUT链默认拒绝，检查是否有8080规则"
    if sudo iptables -L INPUT -n | grep -q "8080"; then
        echo "   ✅ 找到8080端口规则"
    else
        echo "   ❌ 未找到8080端口规则"
        read -p "   是否添加规则？(y/n): " ADD_IPTABLES
        if [ "$ADD_IPTABLES" = "y" ]; then
            sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
            echo "   ✅ 已添加iptables规则"
        fi
    fi
fi
echo ""

# 4. 测试本地访问
echo "🔍 步骤4: 测试本地访问"
echo "   测试地址: http://$SERVER_IP:8080/api/v1/auth/login"
RESPONSE=$(curl -s -w "\n%{http_code}" http://$SERVER_IP:8080/api/v1/auth/login \
    -X POST \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"admin123"}' \
    --connect-timeout 3 \
    --max-time 5)
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "   ✅ 本地访问成功 (HTTP $HTTP_CODE)"
else
    echo "   ❌ 本地访问失败 (HTTP $HTTP_CODE)"
    echo "   响应: $(echo "$RESPONSE" | head -n-1)"
fi
echo ""

# 5. 检查Docker网络
echo "🔍 步骤5: 检查Docker网络配置"
DOCKER_PORTS=$(sudo docker port suyuan-api 2>/dev/null)
if [ -n "$DOCKER_PORTS" ]; then
    echo "   Docker端口映射:"
    echo "$DOCKER_PORTS" | while read line; do
        echo "     $line"
    done
    
    if echo "$DOCKER_PORTS" | grep -q "0.0.0.0:8080"; then
        echo "   ✅ 端口正确映射到所有接口"
    else
        echo "   ⚠️  端口映射可能有问题"
    fi
else
    echo "   ❌ 无法获取Docker端口信息"
fi
echo ""

# 6. 生成诊断报告
echo "=========================================="
echo "  诊断总结"
echo "=========================================="
echo ""
echo "服务器信息："
echo "  - IP地址: $SERVER_IP"
echo "  - API端口: 8080"
echo "  - 服务状态: $(sudo docker compose ps 2>/dev/null | grep suyuan-api | awk '{print $3}')"
echo ""
echo "其他电脑访问测试："
echo "  请在其他电脑上执行以下命令："
echo ""
echo "  Windows:"
echo "    ping $SERVER_IP"
echo "    Test-NetConnection $SERVER_IP -Port 8080"
echo ""
echo "  Mac/Linux:"
echo "    ping $SERVER_IP"
echo "    curl -v http://$SERVER_IP:8080/api/v1/auth/login"
echo ""
echo "常见问题排查："
echo "  1. 确保其他电脑和服务器在同一WiFi/网络"
echo "  2. 检查路由器是否启用了AP隔离（需关闭）"
echo "  3. 检查Windows/Mac防火墙是否阻止访问"
echo "  4. 查看实时日志: sudo docker compose logs -f api"
echo ""
echo "详细文档: /home/suyuan/LAN_ACCESS_TROUBLESHOOTING.md"
echo ""

# 7. 实时监控选项
read -p "是否启动实时监控（在其他电脑访问时观察日志）？(y/n): " MONITOR
if [ "$MONITOR" = "y" ]; then
    echo ""
    echo "📊 开始监控API日志（按Ctrl+C停止）..."
    echo "现在请让其他电脑尝试访问，观察下方的日志输出"
    echo "----------------------------------------"
    sudo docker compose logs -f api
fi
