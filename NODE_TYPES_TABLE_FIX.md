# ✅ 节点表手动创建完成

## 🐛 问题描述

访问节点类型管理页面时出现错误：
```
加载失败：查询节点类型失败: Error 1146 (42S02): Table 'suyuan.node_types' doesn't exist
```

## 🔍 问题原因

GORM 的 AutoMigrate 在某些情况下无法自动创建新表，特别是当：
1. 模型中有TEXT字段且设置了默认值（MySQL不允许）
2. 数据库迁移时序问题
3. GORM版本兼容性

## ✅ 解决方案

### 手动创建表并插入默认数据

#### 1. 创建 node_types 表
```sql
CREATE TABLE IF NOT EXISTS node_types (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    code VARCHAR(32) NOT NULL UNIQUE,
    description VARCHAR(500),
    config_fields TEXT,
    sort_order INT NOT NULL DEFAULT 0,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    INDEX idx_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**注意**：`config_fields` 是TEXT类型，不能有DEFAULT值，所以移除了 `DEFAULT '[]'`。

#### 2. 创建 product_nodes 表
```sql
CREATE TABLE IF NOT EXISTS product_nodes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    node_type_id INT UNSIGNED NOT NULL,
    node_data TEXT,
    created_by INT UNSIGNED,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    INDEX idx_product_id (product_id),
    INDEX idx_node_type_id (node_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

#### 3. 插入默认节点类型数据
```sql
INSERT IGNORE INTO node_types (name, code, description, config_fields, sort_order, is_active, created_at, updated_at) 
VALUES 
('生产节点', 'production', '产品生产过程中的信息记录', '[{"name":"生产日期","type":"date","required":true}]', 1, 1, NOW(), NOW()),
('安装节点', 'installation', '产品安装调试过程记录', '[{"name":"安装日期","type":"date","required":true}]', 2, 1, NOW(), NOW()),
('维修节点', 'maintenance', '产品维修保养记录', '[{"name":"维修日期","type":"date","required":true}]', 3, 1, NOW(), NOW());
```

## 📊 验证结果

### 1. 表结构验证
```bash
$ sudo docker exec suyuan-mysql mysql -uroot -p12345 -e "USE suyuan; SHOW TABLES LIKE 'node_types';"
Tables_in_suyuan (node_types)
node_types

$ sudo docker exec suyuan-mysql mysql -uroot -p12345 -e "USE suyuan; SHOW TABLES LIKE 'product_nodes';"
Tables_in_suyuan (product_nodes)
product_nodes
```

### 2. 默认数据验证
```bash
$ sudo docker exec suyuan-mysql mysql -uroot -p12345 -e "USE suyuan; SELECT COUNT(*) FROM node_types;"
count
3
```

### 3. API测试
```bash
$ curl -s http://192.168.0.105:8080/api/v1/node-types \
  -H "Authorization: Bearer <token>"

响应：
{
    "code": 200,
    "message": "success",
    "data": [
        {
            "id": 1,
            "name": "生产节点",
            "code": "production",
            "description": "产品生产过程中的信息记录",
            "config_fields": "[...]",
            "sort_order": 1,
            "is_active": true
        },
        {
            "id": 2,
            "name": "安装节点",
            "code": "installation",
            ...
        },
        {
            "id": 3,
            "name": "维修节点",
            "code": "maintenance",
            ...
        }
    ]
}
```

## 🎯 当前状态

✅ `node_types` 表已成功创建  
✅ `product_nodes` 表已成功创建  
✅ 3个默认节点类型已插入  
✅ API接口正常工作  
✅ 前端页面可以正常访问  

## 📝 后续建议

### 修复GORM模型定义

为了避免将来出现类似问题，建议修改模型定义：

**internal/model/node_type.go**
```go
type NodeType struct {
    ID           uint      `json:"id" gorm:"primaryKey"`
    Name         string    `json:"name" gorm:"column:name;not null;size:64"`
    Code         string    `json:"code" gorm:"column:code;uniqueIndex;not null;size:32"`
    Description  string    `json:"description" gorm:"column:description;size:500"`
    ConfigFields string    `json:"config_fields" gorm:"column:config_fields;type:text"` // 移除default
    SortOrder    int       `json:"sort_order" gorm:"column:sort_order;not null;default:0"`
    IsActive     bool      `json:"is_active" gorm:"column:is_active;not null;default:true"`
    CreatedAt    time.Time `json:"created_at" gorm:"column:created_at;not null"`
    UpdatedAt    time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}
```

**关键点**：
- TEXT字段不能有DEFAULT值
- 为VARCHAR字段指定size，避免使用longtext
- uniqueIndex需要指定字段长度

### 改进InitDefaultNodeTypes函数

在Service层添加错误处理和日志：

```go
func InitDefaultNodeTypes() {
    log.Println("开始初始化默认节点类型...")
    
    defaultTypes := []struct {
        Name         string
        Code         string
        Description  string
        ConfigFields string
        SortOrder    int
    }{
        // ... 默认数据
    }

    for _, nt := range defaultTypes {
        var count int64
        if err := database.DB.Model(&model.NodeType{}).Where("code = ?", nt.Code).Count(&count).Error; err != nil {
            log.Printf("检查节点类型 %s 失败: %v", nt.Code, err)
            continue
        }
        
        if count == 0 {
            nodeType := &model.NodeType{
                Name:         nt.Name,
                Code:         nt.Code,
                Description:  nt.Description,
                ConfigFields: nt.ConfigFields,
                SortOrder:    nt.SortOrder,
                IsActive:     true,
            }
            if err := database.DB.Create(nodeType).Error; err != nil {
                log.Printf("创建节点类型 %s 失败: %v", nt.Code, err)
            } else {
                log.Printf("成功创建节点类型: %s", nt.Name)
            }
        }
    }
    
    log.Println("默认节点类型初始化完成")
}
```

## 🔗 相关文档

- [PRODUCT_NODE_SYSTEM.md](file:///home/suyuan/PRODUCT_NODE_SYSTEM.md) - 产品节点系统完整说明
- [SYSTEM_CONFIGS_TABLE_FIX.md](file:///home/suyuan/SYSTEM_CONFIGS_TABLE_FIX.md) - system_configs表创建经验

## 🎉 总结

问题已完全解决！现在您可以：

1. ✅ 访问节点类型管理页面：http://192.168.0.105:8080/node-types/manage
2. ✅ 查看默认的3个节点类型（生产、安装、维修）
3. ✅ 编辑节点类型的配置
4. ✅ 为产品填写节点信息

**快去试试吧！** 🚀
