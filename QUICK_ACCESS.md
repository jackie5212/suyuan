# 🚀 产品溯源系统 - 快速访问指南

## ✅ 系统状态

**服务状态**: ✅ 运行中  
**最后启动**: 2026-05-19 13:51  
**数据库**: ✅ 已连接  
**API端口**: 8080

---

## 🌐 访问地址

### Web 登录页面
```
http://localhost:8080/
或
http://localhost:8080/login
```

### API 基础地址
```
http://localhost:8080/api/v1
```

---

## 👤 可用账户

### 测试账户（快速体验）

| 用户名 | 密码 | 角色 | 说明 |
|--------|------|------|------|
| **admin** | admin123 | 企业管理员 | ✅ 已关联企业 |
| **superadmin** | super@2026 | 超级管理员 | 可审核企业 |
| **user** | user123 | 普通消费者 | 基础用户 |

### 注册新账户

访问 http://localhost:8080/ ，点击"没有账户？立即注册"按钮

**注册要求**：
- 用户名：3-20个字符
- 密码：6-20个字符
- 昵称：最多50个字符
- 手机号：11位数字

---

## 🎯 快速开始

### 方式1：使用浏览器（推荐）

1. **打开浏览器**，访问：`http://localhost:8080/`
2. **输入账户信息**：
   - 用户名：`admin`
   - 密码：`admin123`
3. **点击"登录"按钮**
4. **登录成功**后会显示欢迎信息和Token

### 方式2：使用 curl 命令

```bash
# 登录
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# 响应示例
{
  "code": 200,
  "message": "success",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "user": {
      "id": 4,
      "nickname": "系统管理员",
      "role": 1
    }
  }
}
```

---

## 🔑 使用 Token 访问 API

登录后会获得 JWT Token，在后续请求中使用：

```bash
# 保存 token
TOKEN="你的token字符串"

# 获取用户信息
curl http://localhost:8080/api/v1/auth/profile \
  -H "Authorization: Bearer $TOKEN"

# 获取企业信息
curl http://localhost:8080/api/v1/enterprise/info \
  -H "Authorization: Bearer $TOKEN"

# 注册企业
curl -X POST http://localhost:8080/api/v1/enterprise/register \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "name": "我的公司",
    "credit_code": "91110000MA0012345X",
    "address": "公司地址",
    "contact": "联系人",
    "phone": "13800138000"
  }'
```

---

## 📋 主要功能模块

### ✅ 已完成并可用

#### 1. 用户认证
- [x] 用户注册
- [x] 用户登录（多种方式的）
- [x] Token 认证
- [x] 密码加密存储

#### 2. 企业管理
- [x] 企业注册
- [x] 企业信息查询
- [x] 企业信息更新
- [x] 企业审核（管理员）

### 🔜 即将开发

- [ ] 产品分类管理
- [ ] 产品信息管理
- [ ] 批次管理
- [ ] 溯源节点
- [ ] 质量检测
- [ ] 扫码功能

---

## 🧪 完整测试流程

### 测试1：新用户注册与登录

```bash
# 1. 注册新用户
curl -X POST http://localhost:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "test123456",
    "nickname": "测试用户",
    "phone": "13800138000"
  }'

# 2. 使用新账户登录
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"test123456"}'
```

### 测试2：企业注册流程

```bash
# 1. 登录获取 token
TOKEN=$(curl -s -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}' | \
  python3 -c "import sys, json; print(json.load(sys.stdin)['data']['token'])")

# 2. 注册企业
curl -X POST http://localhost:8080/api/v1/enterprise/register \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "name": "测试科技有限公司",
    "credit_code": "91110000MA0012345X",
    "address": "北京市朝阳区测试路123号",
    "contact": "张三",
    "phone": "13800138000",
    "description": "一家测试公司"
  }'

# 3. 查看企业信息
curl http://localhost:8080/api/v1/enterprise/info \
  -H "Authorization: Bearer $TOKEN"
```

### 测试3：企业审核（超级管理员）

```bash
# 1. 超级管理员登录
TOKEN=$(curl -s -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"superadmin","password":"super@2026"}' | \
  python3 -c "import sys, json; print(json.load(sys.stdin)['data']['token'])")

# 2. 审核通过企业（假设企业ID为1）
curl -X POST http://localhost:8080/api/v1/enterprise/approve \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"enterprise_id": 1}'
```

---

## 📊 系统信息

### 技术栈
- **后端**: Go 1.21 + Gin Framework
- **数据库**: MySQL 8.0
- **认证**: JWT (JSON Web Token)
- **密码加密**: bcrypt
- **部署**: Docker Compose

### 容器状态
```bash
# 查看容器状态
sudo docker ps

# 查看 API 日志
sudo docker logs suyuan-api

# 查看 MySQL 日志
sudo docker logs suyuan-mysql

# 重启服务
sudo docker compose restart
```

### 数据库信息
- **主机**: mysql (Docker内部网络)
- **端口**: 3306
- **用户**: root
- **密码**: 12345
- **数据库**: suyuan

---

## ⚠️ 注意事项

1. **首次使用建议**：
   - 先使用测试账户登录体验
   - 熟悉界面后再注册新账户

2. **企业注册**：
   - 需要有效的18位统一社会信用代码
   - 注册后状态为"待审核"
   - 需要超级管理员审核通过后才能正常使用

3. **Token 有效期**：
   - Token 有效期为 2 小时
   - 过期后需要重新登录

4. **数据安全**：
   - 所有密码均已 bcrypt 加密存储
   - Token 请妥善保管，不要泄露

---

## 🆘 常见问题

### Q1: 无法访问登录页面？
**A**: 检查服务是否正常运行
```bash
sudo docker ps
# 应该看到 suyuan-api 和 suyuan-mysql 两个容器
```

### Q2: 登录失败？
**A**: 检查用户名和密码是否正确，注意区分大小写

### Q3: Token 无效？
**A**: Token 可能已过期，请重新登录获取新 Token

### Q4: 企业注册失败？
**A**: 检查统一社会信用代码是否已被注册

---

## 📞 技术支持

如有问题，请查看：
- [工作计划](WORK_PLAN.md)
- [功能清单](FEATURES_COMPLETED.md)
- [今日进度](DAILY_PROGRESS_2026-05-19.md)

---

**祝您使用愉快！** 🎉

**最后更新**: 2026-05-19 13:52
