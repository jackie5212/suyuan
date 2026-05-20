# 快速开始指南

## 前置准备

1. **安装 Go 1.21+**
   - 下载地址: https://golang.org/dl/
   - 验证安装: `go version`

2. **安装 MySQL 8.0+**
   - 下载地址: https://dev.mysql.com/downloads/mysql/
   - 或使用 Docker: `docker run --name mysql -e MYSQL_ROOT_PASSWORD=password -p 3306:3306 -d mysql:8.0`

3. **安装微信开发者工具**
   - 下载地址: https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html

## 第一步: 初始化数据库

```bash
# 方法1: 使用命令行
mysql -u root -p < scripts/init_db.sql

# 方法2: 使用Docker Compose (会自动初始化)
docker-compose up -d mysql
```

## 第二步: 配置后端

编辑 `configs/config.yaml`:

```yaml
database:
  host: localhost      # MySQL地址
  port: 3306
  user: root
  password: password   # 改为你的MySQL密码
  dbname: suyuan

wechat:
  appid: wx1234567890  # 改为你的小程序AppID
  secret: abcdefg      # 改为你的小程序Secret
```

## 第三步: 启动后端服务

```bash
# 方法1: 直接运行
cd cmd/server
go run main.go

# 方法2: 使用启动脚本 (Windows)
start.bat

# 方法3: 使用启动脚本 (Linux/Mac)
chmod +x start.sh
./start.sh

# 方法4: 使用Docker Compose
docker-compose up -d
```

服务启动后,访问 `http://localhost:8080` 应该能看到服务运行。

## 第四步: 配置小程序

1. 打开微信开发者工具
2. 选择"导入项目"
3. 选择目录: `d:\github\suyuan\miniprogram`
4. AppID: 填写你的小程序AppID (测试可用 touristappid)
5. 点击"导入"

## 第五步: 修改小程序API地址

编辑 `miniprogram/app.js`,修改 `apiBaseUrl`:

```javascript
globalData: {
  apiBaseUrl: 'http://localhost:8080/api/v1'  // 开发环境
  // apiBaseUrl: 'https://your-domain.com/api/v1'  // 生产环境
}
```

**注意**: 
- 开发时需要在微信公众平台配置服务器域名
- 或在开发者工具中勾选"不校验合法域名"

## 第六步: 编译运行

在微信开发者工具中点击"编译",即可看到小程序界面。

## 测试流程

### 消费者端测试

1. **登录**
   - 打开小程序 → 自动跳转登录页
   - 点击"微信一键登录"

2. **扫码溯源**
   - 点击底部"扫码"标签
   - 扫描产品二维码 (或手动输入批次号)
   - 查看溯源详情

3. **浏览产品**
   - 首页查看产品列表
   - 点击产品查看详情

### 企业端测试 (需要Postman或类似工具)

1. **注册企业**
```bash
POST http://localhost:8080/api/v1/enterprise/register
Content-Type: application/json

{
  "name": "测试企业",
  "credit_code": "91110000000000000X",
  "address": "北京市朝阳区",
  "contact": "张三",
  "phone": "13800138000"
}
```

2. **创建产品**
```bash
POST http://localhost:8080/api/v1/products
Authorization: Bearer YOUR_TOKEN

{
  "category_id": 1,
  "name": "有机苹果",
  "spec": "500g/盒",
  "description": "新鲜有机苹果"
}
```

3. **创建批次**
```bash
POST http://localhost:8080/api/v1/batches
Authorization: Bearer YOUR_TOKEN

{
  "product_id": 1,
  "batch_no": "BATCH001",
  "produce_date": "2026-05-19",
  "quantity": 1000
}
```

4. **添加溯源节点**
```bash
POST http://localhost:8080/api/v1/traces
Authorization: Bearer YOUR_TOKEN

{
  "batch_id": 1,
  "node_type": "production",
  "node_name": "种植基地",
  "operator": "李四",
  "location": "山东烟台",
  "latitude": 37.5,
  "longitude": 121.4,
  "description": "有机种植,无农药"
}
```

## 常见问题

### 1. 数据库连接失败

**错误**: `数据库连接失败: dial tcp [::1]:3306: connect: connection refused`

**解决**:
- 检查MySQL是否启动
- 检查 `config.yaml` 中的数据库配置
- 确认用户名密码正确

### 2. 微信登录失败

**错误**: `微信登录失败: invalid appid`

**解决**:
- 检查 `config.yaml` 中的 appid 和 secret
- 确保在微信公众平台配置了正确的服务器域名
- 开发时可暂时使用测试号

### 3. 小程序请求失败

**错误**: `request:fail url not in domain list`

**解决**:
- 在开发者工具中勾选"不校验合法域名"
- 或在微信公众平台配置服务器域名

### 4. 端口被占用

**错误**: `listen tcp :8080: bind: Only one usage of each socket address`

**解决**:
- 修改 `config.yaml` 中的端口
- 或关闭占用8080端口的程序

## 下一步

- 阅读 [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) 了解项目结构
- 查看 [README.md](README.md) 了解完整功能
- 根据业务需求扩展功能

## 技术支持

如有问题,请查阅:
1. README.md - 完整文档
2. PROJECT_STRUCTURE.md - 项目结构说明
3. 代码注释 - 每个文件都有详细注释

祝使用愉快! 🎉
