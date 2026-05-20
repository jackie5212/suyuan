# ✅ 局域网访问问题已修复

## 🔧 问题原因

**症状**：在其他电脑访问登录页面，输入用户名密码后显示"网络错误"或"failed to fetch"

**根本原因**：Web管理后台的HTML页面中，API地址配置为 `localhost:8080`，导致其他电脑无法访问。

---

## ✅ 已修复的文件

以下3个文件的API地址已从 `localhost` 更新为 `192.168.0.105`：

### 1. login.html（登录页面）
- **文件路径**: `/home/suyuan/static/login.html`
- **修改内容**: 
  ```javascript
  // 修改前
  const API_BASE_URL = 'http://localhost:8080/api/v1';
  
  // 修改后
  const API_BASE_URL = 'http://192.168.0.105:8080/api/v1'; // 局域网地址
  ```

### 2. dashboard.html（管理后台首页）
- **文件路径**: `/home/suyuan/static/dashboard.html`
- **修改内容**: 同上

### 3. enterprise-register.html（企业注册页面）
- **文件路径**: `/home/suyuan/static/enterprise-register.html`
- **修改内容**: 同上

---

## 📋 其他页面说明

以下管理页面使用的是**相对路径** `/api/v1`，它们通过Go API服务的静态文件路由提供服务，**不需要修改**：

- category-manage.html（分类管理）
- product-list.html（产品列表）
- product-create.html（产品创建）
- batch-manage.html（批次管理）
- trace-manage.html（溯源节点管理）
- quality-manage.html（质量检测管理）
- scan-stats.html（扫码统计）

这些页面在浏览器中访问时，会自动使用当前页面的域名/IP，所以无论从哪里访问都能正常工作。

---

## 🎯 现在可以正常使用了

### 访问方式

**在任何局域网内的电脑上，打开浏览器访问：**

```
http://192.168.0.105:8080/login
```

或

```
http://192.168.0.105:8080/
```

### 测试账号

```
用户名: admin
密码: admin123
```

---

## 🔍 验证步骤

### 1. 在本机测试
```bash
curl http://192.168.0.105:8080/api/v1/auth/login \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'
```

应该返回包含token的JSON数据。

### 2. 在其他电脑测试

**步骤：**
1. 打开浏览器
2. 访问 `http://192.168.0.105:8080/login`
3. 输入用户名和密码
4. 点击登录
5. 应该能成功登录并跳转到dashboard

**如果仍然失败，请检查：**
- 两台电脑是否在同一网络
- Windows/Mac防火墙是否阻止访问
- 浏览器控制台是否有错误信息（按F12查看）

---

## 🛠️ 如果IP地址变化

如果您的电脑IP地址发生变化（例如重启路由器后），需要：

### 1. 获取新IP
```bash
hostname -I | awk '{print $1}'
```

### 2. 批量更新所有HTML文件

运行以下命令自动替换：

```bash
# 假设新IP是 192.168.0.XXX
NEW_IP="192.168.0.XXX"

# 更新所有HTML文件
sed -i "s/192\.168\.0\.[0-9]*/$NEW_IP/g" /home/suyuan/static/*.html

# 更新小程序配置
sed -i "s/192\.168\.0\.[0-9]*/$NEW_IP/g" /home/suyuan/miniprogram/app.js
```

### 3. 重启服务
```bash
cd /home/suyuan
sudo docker compose restart api
```

---

## 💡 建议：设置静态IP

为了避免IP地址变化导致的问题，建议为您的Ubuntu服务器设置静态IP。

### 方法1：在路由器中设置DHCP保留

1. 登录路由器管理界面
2. 找到"DHCP服务器"或"局域网设置"
3. 找到"地址保留"或"静态DHCP"
4. 添加规则：将您电脑的MAC地址绑定到 `192.168.0.105`

### 方法2：在Ubuntu中设置静态IP

编辑网络配置文件：
```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

添加配置：
```yaml
network:
  version: 2
  ethernets:
    enp0s3:  # 网卡名称，根据实际情况修改
      dhcp4: no
      addresses:
        - 192.168.0.105/24
      gateway4: 192.168.0.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 114.114.114.114
```

应用配置：
```bash
sudo netplan apply
```

---

## 📊 网络架构说明

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│  其他电脑    │         │   路由器      │         │ Ubuntu服务器 │
│  (浏览器)   │◄────────┤  (WiFi网络)   ├────────►│             │
│             │  HTTP   │              │  HTTP   │  Docker     │
│ 任意IP      │         │ 192.168.0.1  │         │192.168.0.105│
└─────────────┘         └──────────────┘         └──────┬──────┘
                                                        │
                                              ┌─────────▼────────┐
                                              │  Go API服务       │
                                              │  Port: 8080       │
                                              │                   │
                                              │  - 提供API接口    │
                                              │  - 提供静态页面   │
                                              └──────────────────┘
```

---

## 🚀 快速诊断脚本

如果以后遇到类似问题，可以运行：

```bash
/home/suyuan/diagnose-lan.sh
```

这个脚本会自动检查：
- Docker服务状态
- 端口监听情况
- 防火墙设置
- API连接测试
- 小程序配置

---

## 📞 常见问题

### Q1: 为什么有些页面用完整URL，有些用相对路径？

**A:** 
- **完整URL** (`http://192.168.0.105:8080/api/v1`)：用于直接通过IP访问的场景，如登录页面
- **相对路径** (`/api/v1`)：用于通过Go服务提供的静态页面，会自动适配当前访问的域名/IP

### Q2: 可以在外网访问吗？

**A:** 
当前配置仅支持局域网访问。如果需要外网访问，需要：
1. 配置内网穿透（如ngrok、frp）
2. 或使用有公网IP的服务器
3. 并配置HTTPS证书

### Q3: 如何查看所有可访问的页面？

**A:** 
访问以下URL：
- 登录页面: `http://192.168.0.105:8080/login`
- 管理后台: `http://192.168.0.105:8080/dashboard`
- 分类管理: `http://192.168.0.105:8080/category/manage`
- 产品管理: `http://192.168.0.105:8080/product/list`
- 批次管理: `http://192.168.0.105:8080/batch/manage`
- 溯源节点: `http://192.168.0.105:8080/trace/manage`
- 质量检测: `http://192.168.0.105:8080/quality/manage`
- 扫码统计: `http://192.168.0.105:8080/scan/stats`

---

## ✅ 修复完成

现在您可以在局域网内的任何电脑上访问系统了！

**测试地址**: `http://192.168.0.105:8080/login`
