# ✅ 系统设置功能完成

## 🎯 功能概述

成功实现了**系统设置**功能，允许管理员自定义项目名称，所有页面的标题会自动同步更新。

---

## 📋 已实现的功能

### 1. **数据库模型**
创建了 `system_configs` 表来存储系统配置：
- `config_key` - 配置键（唯一索引）
- `config_value` - 配置值（TEXT类型）
- `description` - 配置描述
- `created_at`, `updated_at` - 时间戳

**支持的配置项：**
- `project_name` - 项目名称
- `copyright` - 版权信息
- `project_logo` - 项目Logo（预留）

### 2. **后端API**

#### 获取所有系统配置
```
GET /api/v1/configs
Authorization: Bearer <token>

响应示例：
{
  "code": 200,
  "data": {
    "project_name": "碰碰溯源系统",
    "copyright": "© 2026 碰碰科技"
  }
}
```

#### 更新系统配置
```
PUT /api/v1/configs
Authorization: Bearer <token>
Content-Type: application/json

{
  "key": "project_name",
  "value": "碰碰溯源系统"
}

响应示例：
{
  "code": 200,
  "data": {
    "message": "配置更新成功"
  }
}
```

### 3. **系统设置页面**

访问地址：`http://192.168.0.105:8080/system/settings`

**功能特性：**
- ✅ 项目名称输入框（必填）
- ✅ 版权信息输入框（可选）
- ✅ 实时预览效果
- ✅ 保存后自动刷新应用新配置
- ✅ 友好的提示信息

**页面布局：**
```
┌──────────────────────────────────────┐
│ ⚙️ 系统设置                           │
│ 自定义系统名称、版权信息等配置...      │
├──────────────────────────────────────┤
│ 📋 基本设置                           │
│                                      │
│ 项目名称 *                            │
│ [____________________________]       │
│ 设置后，所有页面的标题和Logo区域...    │
│                                      │
│ ┌──────────────────────────────┐    │
│ │ 预览效果：                    │    │
│ │ 碰碰溯源系统                  │    │
│ │ ← 这是侧边栏顶部显示的效果     │    │
│ └──────────────────────────────┘    │
│                                      │
│ 版权信息                              │
│ [____________________________]       │
│ [____________________________]       │
│ 显示在登录页面底部                    │
│                                      │
│        [💾 保存设置]                  │
└──────────────────────────────────────┘
```

### 4. **动态标题更新**

#### Dashboard页面
- ✅ 页面加载时自动获取系统配置
- ✅ 更新浏览器标签页标题
- ✅ 更新侧边栏顶部的项目名称
- ✅ 保存到localStorage供其他页面使用

#### 登录页面
- ✅ 页面加载时自动获取系统配置
- ✅ 更新浏览器标签页标题
- ✅ 更新Logo区域的标题文字

#### 其他管理页面
通过iframe加载的页面会自动继承Dashboard的配置。

---

## 🔧 技术实现

### 后端实现

**1. 数据模型** ([internal/model/system_config.go](file:///home/suyuan/internal/model/system_config.go))
```go
type SystemConfig struct {
    ID          uint      `json:"id" gorm:"primaryKey"`
    ConfigKey   string    `json:"config_key" gorm:"column:config_key;uniqueIndex;not null"`
    ConfigValue string    `json:"config_value" gorm:"column:config_value;type:text"`
    Description string    `json:"description" gorm:"column:description"`
    CreatedAt   time.Time `json:"created_at"`
    UpdatedAt   time.Time `json:"updated_at"`
}
```

**2. Service层** ([internal/service/system_config_service.go](file:///home/suyuan/internal/service/system_config_service.go))
- `GetSystemConfig(key)` - 获取单个配置，不存在时返回默认值
- `GetAllSystemConfigs()` - 获取所有配置
- `UpdateSystemConfig(key, value)` - 更新配置，不存在则创建
- `InitDefaultSystemConfigs()` - 初始化默认配置

**3. Handler层** ([internal/handler/system_config_handler.go](file:///home/suyuan/internal/handler/system_config_handler.go))
- `GetSystemConfigs(c)` - 获取所有配置
- `UpdateSystemConfig(c)` - 更新配置

**4. 路由注册** ([cmd/server/main.go](file:///home/suyuan/cmd/server/main.go))
```go
// API路由
configs := protected.Group("/configs")
{
    configs.GET("", handler.GetSystemConfigs)
    configs.PUT("", handler.UpdateSystemConfig)
}

// 静态页面路由
router.StaticFile("/system/settings", "./static/system-settings.html")
```

### 前端实现

**1. Dashboard页面** ([static/dashboard.html](file:///home/suyuan/static/dashboard.html))
```javascript
async function loadSystemConfig() {
    const response = await fetch(`${API_BASE_URL}/configs`, {
        headers: { 'Authorization': `Bearer ${token}` }
    });
    
    const data = await response.json();
    if (data.code === 200) {
        const projectName = data.data.project_name || '产品溯源系统';
        
        // 更新页面标题
        document.title = `${projectName} - 管理后台`;
        
        // 更新侧边栏标题
        document.querySelector('.sidebar-title').textContent = projectName;
        
        // 保存到localStorage
        localStorage.setItem('systemProjectName', projectName);
    }
}
```

**2. 登录页面** ([static/login.html](file:///home/suyuan/static/login.html))
```javascript
window.addEventListener('DOMContentLoaded', async function() {
    const response = await fetch(`${API_BASE_URL}/configs`);
    const data = await response.json();
    
    if (data.code === 200) {
        const projectName = data.data.project_name || '产品溯源系统';
        document.title = `${projectName} - 登录`;
        document.querySelector('.logo-title').textContent = projectName;
        localStorage.setItem('systemProjectName', projectName);
    }
});
```

**3. 系统设置页面** ([static/system-settings.html](file:///home/suyuan/static/system-settings.html))
- 完整的配置管理UI
- 实时预览功能
- 表单验证和提交

---

## 📖 使用方法

### 步骤1：访问系统设置
1. 登录管理后台
2. 点击左侧侧边栏底部的 **"⚙️ 系统设置"**
3. 进入系统设置页面

### 步骤2：修改项目名称
1. 在"项目名称"输入框中输入新的名称（例如："碰碰溯源系统"）
2. 下方会实时显示预览效果
3. 点击"💾 保存设置"按钮

### 步骤3：查看效果
保存成功后，页面会自动刷新，您会看到：
- ✅ 浏览器标签页标题已更新
- ✅ Dashboard侧边栏顶部显示新名称
- ✅ 退出登录后，登录页面也显示新名称

---

## 🎨 使用场景示例

### 场景1：企业定制
```
原名称：产品溯源系统
改为：XX集团产品溯源管理平台
```

### 场景2：品牌化
```
原名称：产品溯源系统
改为：碰碰溯源
版权：© 2026 碰碰科技有限公司 版权所有
```

### 场景3：多租户部署
```
为不同客户部署时，设置不同的项目名称：
- 客户A：A公司产品溯源系统
- 客户B：B公司质量追溯平台
```

---

## 📁 相关文件

### 后端文件
- [internal/model/system_config.go](file:///home/suyuan/internal/model/system_config.go) - 数据模型
- [internal/service/system_config_service.go](file:///home/suyuan/internal/service/system_config_service.go) - 业务逻辑
- [internal/handler/system_config_handler.go](file:///home/suyuan/internal/handler/system_config_handler.go) - HTTP处理
- [cmd/server/main.go](file:///home/suyuan/cmd/server/main.go) - 路由注册和初始化

### 前端文件
- [static/system-settings.html](file:///home/suyuan/static/system-settings.html) - 系统设置页面
- [static/dashboard.html](file:///home/suyuan/static/dashboard.html) - Dashboard（集成配置加载）
- [static/login.html](file:///home/suyuan/static/login.html) - 登录页面（集成配置加载）
- [static/js/system-config.js](file:///home/suyuan/static/js/system-config.js) - 通用配置工具函数

---

## ✨ 核心优势

| 特性 | 说明 |
|------|------|
| **全局生效** | 修改一次，所有页面自动更新 |
| **实时预览** | 输入时即可看到效果 |
| **持久化存储** | 配置保存在数据库中，重启不丢失 |
| **默认值保护** | 未配置时使用默认值，不会出错 |
| **易于扩展** | 可轻松添加更多配置项 |

---

## 🔮 未来扩展建议

### 1. 更多配置项
- Logo图片上传
- 主题颜色选择
- 语言设置
- 邮件服务器配置
- 短信服务配置

### 2. 配置分组
- 基本设置
- 外观设置
- 通知设置
- 安全设置

### 3. 配置历史
- 记录配置变更历史
- 支持回滚到之前的配置

### 4. 权限控制
- 只有超级管理员可以修改系统配置
- 节点管理员只能查看

---

## 🎉 总结

系统设置功能已完全实现并部署成功！现在您可以：

1. ✅ 自定义项目名称
2. ✅ 所有页面标题自动同步
3. ✅ 配置持久化保存
4. ✅ 实时预览效果
5. ✅ 易于扩展更多配置项

**访问地址：** http://192.168.0.105:8080/system/settings

快去试试吧！🚀
