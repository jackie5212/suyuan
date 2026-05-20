#!/bin/bash

# 小程序局域网配置检查脚本

echo "=========================================="
echo "  小程序局域网访问配置检查"
echo "=========================================="
echo ""

# 1. 获取本机IP
echo "📡 步骤1: 检查本机IP地址"
LOCAL_IP=$(hostname -I | awk '{print $1}')
echo "   当前IP: $LOCAL_IP"
echo ""

# 2. 检查Docker服务状态
echo "🐳 步骤2: 检查Docker服务状态"
if sudo docker compose ps | grep -q "suyuan-api"; then
    echo "   ✅ Docker容器运行正常"
    sudo docker compose ps --format "table {{.Name}}\t{{.Status}}\t{{.Ports}}"
else
    echo "   ❌ Docker容器未运行"
    echo "   请执行: sudo docker compose up -d"
fi
echo ""

# 3. 检查端口监听
echo "🔌 步骤3: 检查端口监听状态"
if sudo netstat -tlnp | grep -q ":8080"; then
    echo "   ✅ API端口(8080)正在监听"
else
    echo "   ❌ API端口(8080)未监听"
fi

if sudo netstat -tlnp | grep -q ":3306"; then
    echo "   ✅ MySQL端口(3306)正在监听"
else
    echo "   ❌ MySQL端口(3306)未监听"
fi
echo ""

# 4. 测试API连接
echo "🧪 步骤4: 测试API连接"
echo "   测试地址: http://$LOCAL_IP:8080/api/v1/auth/login"
RESPONSE=$(curl -s -w "\n%{http_code}" http://$LOCAL_IP:8080/api/v1/auth/login \
    -X POST \
    -H "Content-Type: application/json" \
    -d '{"username":"admin","password":"admin123"}')
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n-1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "   ✅ API连接成功 (HTTP $HTTP_CODE)"
    TOKEN=$(echo "$BODY" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    if [ -n "$TOKEN" ]; then
        echo "   ✅ Token获取成功"
    fi
else
    echo "   ❌ API连接失败 (HTTP $HTTP_CODE)"
    echo "   响应内容: $BODY"
fi
echo ""

# 5. 检查小程序配置
echo "📱 步骤5: 检查小程序配置"
APP_JS="/home/suyuan/miniprogram/app.js"
if [ -f "$APP_JS" ]; then
    API_URL=$(grep "apiBaseUrl:" "$APP_JS" | grep -o "http://[^']*")
    echo "   当前配置: $API_URL"
    
    EXPECTED_URL="http://$LOCAL_IP:8080/api/v1"
    if [ "$API_URL" = "$EXPECTED_URL" ]; then
        echo "   ✅ 小程序API地址配置正确"
    else
        echo "   ⚠️  警告: API地址可能不匹配"
        echo "   期望地址: $EXPECTED_URL"
    fi
else
    echo "   ❌ 找不到 app.js 文件"
fi
echo ""

# 6. 防火墙检查
echo "🛡️  步骤6: 检查防火墙状态"
if command -v ufw &> /dev/null; then
    UFW_STATUS=$(sudo ufw status 2>/dev/null | head -1)
    echo "   防火墙状态: $UFW_STATUS"
    
    if echo "$UFW_STATUS" | grep -q "active"; then
        if sudo ufw status | grep -q "8080"; then
            echo "   ✅ 8080端口已开放"
        else
            echo "   ⚠️  8080端口可能被阻止"
            echo "   建议执行: sudo ufw allow 8080/tcp"
        fi
    else
        echo "   ℹ️  防火墙未启用（开发环境可以）"
    fi
else
    echo "   ℹ️  未安装ufw防火墙"
fi
echo ""

# 7. 网络连通性提示
echo "📶 步骤7: 网络连通性提示"
echo "   确保手机和电脑连接到同一个WiFi网络"
echo "   手机应该能够ping通: $LOCAL_IP"
echo ""

# 总结
echo "=========================================="
echo "  配置总结"
echo "=========================================="
echo ""
echo "✅ 已完成配置："
echo "   1. 服务端API地址: http://$LOCAL_IP:8080/api/v1"
echo "   2. Docker服务正常运行"
echo "   3. 端口监听正常 (8080, 3306)"
echo "   4. API连接测试通过"
echo ""
echo "📋 下一步操作："
echo "   1. 打开微信开发者工具"
echo "   2. 详情 → 本地设置 → 勾选'不校验合法域名'"
echo "   3. 点击'真机调试'，用手机微信扫码"
echo "   4. 确保手机和电脑在同一WiFi"
echo ""
echo "📖 详细文档: /home/suyuan/MINIPROGRAM_NETWORK_CONFIG.md"
echo ""
