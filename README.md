# 产品溯源系统

一个基于 Go 后端、MySQL 数据库和微信小程序的完整产品溯源系统。

## 功能特性

### 后端功能
- ✅ 微信登录认证
- ✅ JWT Token 鉴权
- ✅ 企业管理（注册、认证）
- ✅ 产品管理（CRUD、分类）
- ✅ 批次管理（自动生成二维码）
- ✅ 溯源节点管理（生产、加工、仓储、物流、销售）
- ✅ 质量检测报告上传
- ✅ 扫码记录统计
- ✅ RESTful API 接口

### 小程序功能
- ✅ 微信一键登录
- ✅ 扫码查询溯源信息
- ✅ 溯源时间轴展示
- ✅ 检测报告查看
- ✅ 企业信息展示
- ✅ 产品列表浏览
- ✅ 地理位置记录

## 技术栈

### 后端
- **语言**: Go 1.21+
- **框架**: Gin
- **ORM**: GORM
- **数据库**: MySQL 8.0
- **认证**: JWT (golang-jwt/jwt/v5)
- **二维码**: skip2/go-qrcode
- **配置**: Viper

### 前端
- **平台**: 微信小程序
- **样式**: WXSS

## 项目结构

```
suyuan/
├── cmd/server/              # 应用入口
├── internal/
│   ├── config/             # 配置管理
│   ├── database/           # 数据库连接
│   ├── middleware/         # 中间件
│   ├── model/              # 数据模型
│   ├── handler/            # HTTP处理器
│   ├── service/            # 业务逻辑
│   └── utils/              # 工具函数
├── miniprogram/            # 微信小程序代码
├── configs/                # 配置文件
├── scripts/                # 脚本文件
└── uploads/                # 上传文件目录
```

## 快速开始

### 环境要求
- Go 1.21+
- MySQL 8.0+
- 微信开发者工具

### 1. 安装依赖

```bash
cd suyuan
go mod download
```

### 2. 配置数据库

执行数据库初始化脚本：

```bash
mysql -u root -p < scripts/init_db.sql
```

### 3. 修改配置

编辑 `configs/config.yaml`：

```yaml
database:
  host: localhost
  port: 3306
  user: root
  password: your_password  # 修改为你的数据库密码
  dbname: suyuan

wechat:
  appid: your_appid        # 修改为你的小程序AppID
  secret: your_secret      # 修改为你的小程序Secret
```

### 4. 启动后端服务

```bash
cd cmd/server
go run main.go
```

服务将在 `http://localhost:8080` 启动。

### 5. 运行小程序

1. 打开微信开发者工具
2. 导入 `miniprogram` 目录
3. 填写你的小程序 AppID
4. 编译运行

## API 文档

### 认证接口
- `POST /api/v1/auth/login` - 微信登录

### 企业接口
- `POST /api/v1/enterprise/register` - 企业注册
- `GET /api/v1/enterprise/info` - 获取企业信息
- `PUT /api/v1/enterprise/update` - 更新企业信息

### 产品接口
- `POST /api/v1/products` - 创建产品
- `GET /api/v1/products` - 产品列表
- `GET /api/v1/products/:id` - 产品详情
- `PUT /api/v1/products/:id` - 更新产品
- `DELETE /api/v1/products/:id` - 删除产品
- `GET /api/v1/categories` - 产品分类

### 批次接口
- `POST /api/v1/batches` - 创建批次
- `GET /api/v1/batches` - 批次列表
- `GET /api/v1/batches/:batch_no` - 批次详情（含溯源信息）

### 溯源接口
- `POST /api/v1/traces` - 添加溯源节点
- `GET /api/v1/traces/batch/:batch_no` - 获取溯源链
- `PUT /api/v1/traces/:id` - 更新节点
- `DELETE /api/v1/traces/:id` - 删除节点

### 质量接口
- `POST /api/v1/quality/reports` - 上传检测报告
- `GET /api/v1/quality/reports/batch/:batch_no` - 获取检测报告

### 扫码接口
- `POST /api/v1/scan/record` - 记录扫码
- `GET /api/v1/scan/stats/:batch_no` - 扫码统计

## 数据库设计

主要数据表：
- `users` - 用户表
- `enterprises` - 企业表
- `products` - 产品表
- `product_batches` - 产品批次表
- `trace_nodes` - 溯源节点表
- `quality_reports` - 检测报告表
- `scan_logs` - 扫码记录表
- `categories` - 产品分类表

详见 `scripts/init_db.sql`

## 部署

### Docker 部署

创建 `docker-compose.yml`：

```yaml
version: '3'
services:
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: password
      MYSQL_DATABASE: suyuan
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
      - ./scripts/init_db.sql:/docker-entrypoint-initdb.d/init.sql

  api:
    build: .
    ports:
      - "8080:8080"
    depends_on:
      - mysql
    environment:
      DB_HOST: mysql
      DB_PASSWORD: password

volumes:
  mysql_data:
```

构建并运行：

```bash
docker-compose up -d
```

## 开发说明

### 添加新的溯源节点类型

1. 在 `internal/model/trace.go` 中添加常量
2. 在小程序 `pages/trace/trace.js` 中更新 `getNodeTypeText` 方法

### 自定义二维码内容

修改 `internal/handler/batch_handler.go` 中的 `CreateBatch` 函数，调整 `qrData` 格式。

## 注意事项

1. **微信小程序配置**：需要在微信公众平台配置服务器域名
2. **HTTPS**：生产环境必须使用 HTTPS
3. **文件上传**：当前使用本地存储，生产环境建议使用 OSS
4. **安全性**：生产环境请修改 JWT Secret 密钥

## License

MIT

## 联系方式

如有问题，请提交 Issue。
