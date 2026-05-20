# 🧪 局域网访问测试指南

## ✅ 问题已修复

**修复内容**：将所有Web管理后台页面的API地址从 `localhost:8080` 更新为 `192.168.0.105:8080`

**影响范围**：
- ✅ login.html（登录页面）
- ✅ dashboard.html（管理后台）
- ✅ enterprise-register.html（企业注册）

---

## 📱 测试步骤

### 在其他电脑上测试

#### 步骤1：打开浏览器
在任何局域网内的电脑上，打开Chrome、Firefox、Edge等浏览器。

#### 步骤2：访问登录页面
在地址栏输入：
```
http://192.168.0.105:8080/login
```

#### 步骤3：输入账号密码
```
用户名: admin
密码: admin123
```

#### 步骤4：点击登录
应该能成功登录并跳转到管理后台。

---

## 🔍 如果仍然失败

### 检查清单

#### 1. 网络连通性测试
在其他电脑上打开命令行：

**Windows:**
```cmd
ping 192.168.0.105
```

**Mac/Linux:**
```bash
ping 192.168.0.105
```

**预期结果**：应该能收到回复
```
来自 192.168.0.105 的回复: 字节=32 时间=2ms TTL=64
```

#### 2. 端口测试

**Windows PowerShell:**
```powershell
Test-NetConnection 192.168.0.105 -Port 8080
```

**Mac/Linux:**
```bash
nc -zv 192.168.0.105 8080
```

**预期结果**：连接成功

#### 3. 直接测试API

**在任何电脑上运行：**
```bash
curl http://192.168.0.105:8080/api/v1/auth/login \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'
```

**预期结果**：返回包含token的JSON数据

#### 4. 检查浏览器控制台

1. 在登录页面按 **F12** 打开开发者工具
2. 切换到 **Console**（控制台）标签
3. 尝试登录
4. 查看是否有错误信息

**常见错误：**
- `Failed to fetch` - 网络不通或CORS问题
- `Network Error` - 服务器无响应
- `404 Not Found` - API路径错误

#### 5. 查看服务器日志

在Ubuntu服务器上运行：
```bash
sudo docker compose logs -f api
```

然后在其他电脑尝试登录，观察日志输出。

**正常日志示例：**
```
[GIN] 2026/05/20 - 12:00:00 | 200 |  12.345ms | 192.168.0.106 | POST "/api/v1/auth/login"
```

---

## 🎯 可访问的页面列表

修复后，以下页面都可以在局域网内访问：

| 页面名称 | URL | 说明 |
|---------|-----|------|
| 登录页面 | http://192.168.0.105:8080/login | 系统入口 |
| 管理后台 | http://192.168.0.105:8080/dashboard | 功能导航 |
| 分类管理 | http://192.168.0.105:8080/category/manage | 产品分类 |
| 产品列表 | http://192.168.0.105:8080/product/list | 产品管理 |
| 创建产品 | http://192.168.0.105:8080/product/create | 新增产品 |
| 批次管理 | http://192.168.0.105:8080/batch/manage | 生产批次 |
| 溯源节点 | http://192.168.0.105:8080/trace/manage | 节点管理 |
| 质量检测 | http://192.168.0.105:8080/quality/manage | 质检报告 |
| 扫码统计 | http://192.168.0.105:8080/scan/stats | 数据统计 |

---

## 💡 快速验证脚本

在其他电脑的浏览器控制台中运行（F12 → Console）：

```javascript
// 测试API连接
fetch('http://192.168.0.105:8080/api/v1/auth/login', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    username: 'admin',
    password: 'admin123'
  })
})
.then(response => response.json())
.then(data => {
  console.log('✅ API连接成功！');
  console.log('Token:', data.data.token);
})
.catch(error => {
  console.error('❌ API连接失败：', error);
});
```

**预期输出：**
```
✅ API连接成功！
Token: eyJhbGci...
```

---

## 🚨 常见问题

### Q1: 显示"无法访问此网站"或"连接超时"

**原因**：网络不通
**解决**：
1. 确认两台电脑在同一WiFi/网络
2. 检查防火墙设置
3. 确认服务器IP正确

### Q2: 能打开登录页面，但登录后显示"网络错误"

**原因**：API地址配置错误（已修复）
**解决**：刷新页面后重试，或清除浏览器缓存

### Q3: 显示CORS错误

**原因**：跨域请求被阻止
**解决**：Go服务已配置CORS，应该不会出现此问题。如出现，请检查浏览器控制台详细错误。

### Q4: 登录后页面空白或跳转失败

**原因**：可能是浏览器缓存问题
**解决**：
1. 按 Ctrl+Shift+R (Windows) 或 Cmd+Shift+R (Mac) 强制刷新
2. 或清除浏览器缓存后重试

---

## 📊 成功的标志

✅ **测试成功的表现：**
1. 能打开登录页面
2. 输入账号密码后能成功登录
3. 自动跳转到管理后台dashboard
4. 能看到各种功能模块的卡片
5. 点击各个功能模块能正常进入对应页面

---

## 🎉 完成！

如果以上测试都通过，说明局域网访问已经完全正常！

您现在可以：
- ✅ 在任何局域网电脑上访问系统
- ✅ 使用浏览器进行所有管理操作
- ✅ 多人同时使用系统

**享受您的产品溯源系统！** 🚀
