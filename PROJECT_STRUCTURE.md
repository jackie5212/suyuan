# 项目结构说明

## 后端部分 (Go)

```
suyuan/
├── cmd/
│   └── server/
│       └── main.go              # 应用入口,路由配置
├── internal/
│   ├── config/
│   │   └── config.go            # 配置管理(使用Viper)
│   ├── database/
│   │   └── mysql.go             # MySQL数据库连接
│   ├── middleware/
│   │   ├── auth.go              # JWT认证中间件
│   │   └── logger.go            # 请求日志中间件
│   ├── model/                   # GORM数据模型
│   │   ├── user.go              # 用户模型
│   │   ├── enterprise.go        # 企业模型
│   │   ├── category.go          # 分类模型
│   │   ├── product.go           # 产品模型
│   │   ├── batch.go             # 批次模型
│   │   ├── trace.go             # 溯源节点模型
│   │   ├── quality.go           # 质量报告模型
│   │   └── scan_log.go          # 扫码记录模型
│   ├── handler/                 # HTTP请求处理器
│   │   ├── auth_handler.go      # 认证接口
│   │   ├── enterprise_handler.go # 企业接口
│   │   ├── product_handler.go   # 产品接口
│   │   ├── batch_handler.go     # 批次接口
│   │   └── trace_handler.go     # 溯源、质量、扫码接口
│   ├── service/                 # 业务逻辑层
│   │   ├── auth_service.go      # 微信登录服务
│   │   ├── product_service.go   # 产品服务
│   │   ├── trace_service.go     # 溯源、质量、扫码服务
│   │   └── qrcode_service.go    # 二维码生成服务
│   └── utils/                   # 工具函数
│       ├── jwt.go               # JWT Token生成和验证
│       └── response.go          # 统一响应格式
├── configs/
│   └── config.yaml              # 配置文件
├── scripts/
│   └── init_db.sql              # 数据库初始化脚本
├── uploads/                     # 上传文件存储目录
├── go.mod                       # Go模块依赖
├── go.sum                       # 依赖校验文件
├── Dockerfile                   # Docker构建文件
└── docker-compose.yml           # Docker编排文件
```

## 小程序部分

```
miniprogram/
├── pages/
│   ├── index/                   # 首页
│   │   ├── index.js             # 页面逻辑
│   │   ├── index.wxml           # 页面结构
│   │   └── index.wxss           # 页面样式
│   ├── login/                   # 登录页
│   │   ├── login.js
│   │   ├── login.wxml
│   │   └── login.wxss
│   ├── scan/                    # 扫码页
│   │   ├── scan.js
│   │   ├── scan.wxml
│   │   └── scan.wxss
│   ├── trace/                   # 溯源详情页
│   │   ├── trace.js
│   │   ├── trace.wxml
│   │   └── trace.wxss
│   ├── enterprise/              # 企业管理页(待完善)
│   ├── product/                 # 产品管理页(待完善)
│   └── stats/                   # 统计页(待完善)
├── images/                      # 图片资源目录
├── app.js                       # 小程序入口
├── app.json                     # 小程序配置
├── app.wxss                     # 全局样式
├── project.config.json          # 项目配置
└── sitemap.json                 # 搜索配置
```

## 核心功能模块

### 1. 认证模块
- 微信登录 (handler/auth_handler.go + service/auth_service.go)
- JWT Token 生成和验证 (utils/jwt.go)
- 认证中间件 (middleware/auth.go)

### 2. 企业管理
- 企业注册、查询、更新 (handler/enterprise_handler.go)
- 企业资质管理

### 3. 产品管理
- 产品 CRUD (handler/product_handler.go + service/product_service.go)
- 产品分类管理
- 产品列表分页查询

### 4. 批次管理
- 批次创建 (自动生成批次号)
- 二维码生成 (service/qrcode_service.go)
- 批次详情查询(含溯源信息)

### 5. 溯源管理
- 溯源节点 CRUD (handler/trace_handler.go + service/trace_service.go)
- 支持5种节点类型: 生产、加工、仓储、物流、销售
- 时间轴展示

### 6. 质量管理
- 检测报告上传
- 报告查询

### 7. 扫码统计
- 扫码记录 (含地理位置)
- 扫码统计分析

## API 路由结构

```
/api/v1
├── /auth
│   ├── POST /login              # 微信登录
│   └── GET /profile             # 获取用户信息
├── /enterprise
│   ├── POST /register           # 企业注册
│   ├── GET /info                # 企业信息
│   └── PUT /update              # 更新企业
├── /products
│   ├── POST /                   # 创建产品
│   ├── GET /                    # 产品列表
│   ├── GET /:id                 # 产品详情
│   ├── PUT /:id                 # 更新产品
│   └── DELETE /:id              # 删除产品
├── /categories
│   └── GET /                    # 分类列表
├── /batches
│   ├── POST /                   # 创建批次
│   ├── GET /                    # 批次列表
│   └── GET /:batch_no           # 批次详情
├── /traces
│   ├── POST /                   # 添加节点
│   ├── GET /batch/:batch_no     # 溯源链
│   ├── PUT /:id                 # 更新节点
│   └── DELETE /:id              # 删除节点
├── /quality
│   ├── POST /reports            # 上传报告
│   └── GET /reports/batch/:batch_no  # 报告列表
└── /scan
    ├── POST /record             # 记录扫码
    └── GET /stats/:batch_no     # 扫码统计
```

## 数据流程

### 扫码溯源流程
1. 用户打开小程序 → 扫码页面
2. 扫描二维码 → 提取批次号
3. 调用 API `/batches/{batch_no}` → 获取溯源信息
4. 调用 API `/scan/record` → 记录扫码
5. 跳转到溯源详情页 → 展示时间轴

### 企业录入流程
1. 企业注册 → 提交资质
2. 创建产品 → 填写产品信息
3. 创建批次 → 生成二维码
4. 添加溯源节点 → 记录各环节信息
5. 上传检测报告 → 完善质量信息

## 技术亮点

1. **分层架构**: handler → service → model,职责清晰
2. **JWT认证**: 无状态认证,支持Token刷新
3. **GORM ORM**: 简化数据库操作,支持自动迁移
4. **二维码生成**: 自动生成包含批次信息的二维码
5. **统一响应**: 标准化的API响应格式
6. **中间件**: 认证、日志等通用功能中间件化
7. **微信小程序**: 原生开发,流畅的用户体验
8. **Docker部署**: 一键部署,环境隔离

## 扩展建议

1. **文件上传**: 集成OSS(阿里云/腾讯云)存储图片和报告
2. **地图集成**: 在溯源详情页展示物流轨迹地图
3. **消息推送**: 接入微信订阅消息,推送批次状态变更
4. **数据分析**: 增加数据看板,可视化溯源数据
5. **区块链**: 将溯源信息上链,增强可信度
6. **多语言**: 支持国际化
7. **权限细化**: RBAC权限模型,更细粒度的权限控制
