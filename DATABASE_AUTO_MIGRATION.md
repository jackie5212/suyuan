# ✅ 数据库表自动管理方案

## 🎯 问题背景

您提出的问题非常正确：**如果每次创建新模型都需要手动创建表，那么数据库就会跟不上代码的变化**。

之前的做法确实有问题：
1. GORM的AutoMigrate在某些情况下无法正确创建表（TEXT字段有DEFAULT值、uniqueIndex等）
2. 每次新增模型都需要手动干预
3. 部署流程不够自动化

## ✅ 解决方案

采用**SQL初始化脚本 + Docker自动执行**的方案：

### 1. 创建初始化脚本

位置：`scripts/init_new_tables.sql`

这个脚本包含：
- ✅ 创建所有新表的SQL语句（使用`CREATE TABLE IF NOT EXISTS`）
- ✅ 插入默认数据（使用`INSERT IGNORE`避免重复）
- ✅ 验证脚本执行结果

**优点**：
- 幂等性：多次执行不会产生副作用
- 可追溯：所有表结构变更都在脚本中
- 易维护：新增表只需修改脚本

### 2. 修复GORM模型定义

为了避免GORM AutoMigrate的问题，修复了模型定义：

**关键修改**：
```go
// ❌ 错误：TEXT字段不能有DEFAULT值
ConfigFields string `gorm:"type:text;default:'[]'"`

// ✅ 正确：移除DEFAULT
ConfigFields string `gorm:"type:text"`

// ❌ 错误：uniqueIndex在TEXT上需要指定长度
Code string `gorm:"uniqueIndex"`

// ✅ 正确：指定VARCHAR长度
Code string `gorm:"uniqueIndex;size:32"`
```

### 3. Service层添加表存在性检查

在初始化函数中添加检查，避免表不存在时报错：

```go
func InitDefaultSystemConfigs() {
    // 先确保表存在
    if !database.DB.Migrator().HasTable(&model.SystemConfig{}) {
        log.Println("system_configs 表不存在，跳过初始化")
        return
    }
    // ... 插入默认数据
}
```

---

## 📖 使用方法

### 方法1：手动执行脚本（推荐用于开发环境）

```bash
# 执行初始化脚本
sudo docker exec -i suyuan-mysql mysql -uroot -p12345 < scripts/init_new_tables.sql
```

### 方法2：集成到Docker启动流程（推荐用于生产环境）

修改 `docker-compose.yml`，在MySQL启动后自动执行脚本：

```yaml
services:
  mysql:
    image: mysql:8.0
    volumes:
      - ./scripts/init_new_tables.sql:/docker-entrypoint-initdb.d/init_new_tables.sql
```

**注意**：`/docker-entrypoint-initdb.d/` 目录下的 `.sql` 文件会在数据库首次初始化时自动执行。

### 方法3：添加到部署脚本

在 `deploy.sh` 或 `deploy-full.sh` 中添加：

```bash
echo "执行数据库初始化脚本..."
sudo docker exec -i suyuan-mysql mysql -uroot -p$MYSQL_ROOT_PASSWORD < scripts/init_new_tables.sql
echo "数据库初始化完成"
```

---

## 📁 相关文件

### SQL脚本
- [scripts/init_new_tables.sql](file:///home/suyuan/scripts/init_new_tables.sql) - 数据库初始化脚本

### 模型文件（已修复）
- [internal/model/system_config.go](file:///home/suyuan/internal/model/system_config.go) - 系统配置模型
- [internal/model/node_type.go](file:///home/suyuan/internal/model/node_type.go) - 节点类型模型

### Service文件（已添加表检查）
- [internal/service/system_config_service.go](file:///home/suyuan/internal/service/system_config_service.go)
- [internal/service/node_type_service.go](file:///home/suyuan/internal/service/node_type_service.go)

---

## 🔄 未来新增表的流程

当您需要创建新表时，按照以下步骤：

### 步骤1：定义Go模型

```go
// internal/model/new_model.go
package model

import "time"

type NewModel struct {
    ID        uint      `json:"id" gorm:"primaryKey"`
    Name      string    `json:"name" gorm:"column:name;not null;size:64"`
    // ... 其他字段
    CreatedAt time.Time `json:"created_at"`
    UpdatedAt time.Time `json:"updated_at"`
}

func (NewModel) TableName() string {
    return "new_models"
}
```

### 步骤2：添加到AutoMigrate

```go
// cmd/server/main.go
func autoMigrate() {
    database.DB.AutoMigrate(
        // ... 现有模型
        &model.NewModel{}, // 添加新模型
    )
    log.Println("数据库表迁移完成")
}
```

### 步骤3：更新SQL初始化脚本

```sql
-- scripts/init_new_tables.sql
CREATE TABLE IF NOT EXISTS new_models (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 步骤4：重新部署

```bash
# 执行脚本
sudo docker exec -i suyuan-mysql mysql -uroot -p12345 < scripts/init_new_tables.sql

# 重启服务
sudo docker compose restart api
```

---

## ✨ 最佳实践建议

### 1. **双保险策略**
- **主要方式**：SQL初始化脚本（可靠、可控）
- **辅助方式**：GORM AutoMigrate（开发时方便）

### 2. **版本控制**
- 将SQL脚本纳入Git版本控制
- 每次表结构变更都提交脚本更新
- 在commit message中说明变更内容

### 3. **迁移历史**
可以考虑使用专业的数据库迁移工具：
- [golang-migrate](https://github.com/golang-migrate/migrate)
- [goose](https://github.com/pressly/goose)
- [Atlas](https://atlasgo.io/)

这些工具可以：
- 管理迁移版本
- 自动回滚
- 生成迁移脚本

### 4. **CI/CD集成**
在持续集成流程中：
```yaml
# .gitlab-ci.yml 或 GitHub Actions
steps:
  - name: Run database migrations
    run: |
      docker exec -i mysql mysql -uroot -p$DB_PASSWORD < scripts/init_new_tables.sql
```

---

## 🎉 总结

现在的方案解决了您的问题：

✅ **自动化**：通过SQL脚本自动创建表和插入数据  
✅ **可靠性**：不依赖GORM AutoMigrate的兼容性  
✅ **可维护**：所有表结构变更集中在一个文件中  
✅ **幂等性**：多次执行不会产生错误  
✅ **易扩展**：新增表只需修改脚本和模型  

**这是一个更加健壮和可维护的数据库管理方案！** 🚀
