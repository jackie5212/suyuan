-- 产品溯源系统数据库初始化脚本
-- 用于创建新表和插入默认数据
-- 注意：执行时必须使用 --default-character-set=utf8mb4 参数

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

USE suyuan;

-- 创建系统配置表
CREATE TABLE IF NOT EXISTS system_configs (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    config_key VARCHAR(64) NOT NULL UNIQUE,
    config_value TEXT,
    description VARCHAR(255),
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    INDEX idx_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 创建节点类型表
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

-- 创建产品节点表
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

-- 插入默认系统配置
INSERT IGNORE INTO system_configs (config_key, config_value, description, created_at, updated_at) 
VALUES 
('project_name', '产品溯源系统', '项目名称，将显示在所有页面标题中', NOW(), NOW()),
('copyright', '© 2026 产品溯源系统', '版权信息', NOW(), NOW());

-- 插入默认节点类型
INSERT IGNORE INTO node_types (name, code, description, config_fields, sort_order, is_active, created_at, updated_at) 
VALUES 
('生产节点', 'production', '产品生产过程中的信息记录', '[{"name":"生产日期","type":"date","required":true},{"name":"生产批次","type":"text","required":true},{"name":"测试过程","type":"textarea","required":false},{"name":"检验报告","type":"textarea","required":false},{"name":"质检员","type":"text","required":false}]', 1, 1, NOW(), NOW()),
('安装节点', 'installation', '产品安装调试过程记录', '[{"name":"安装日期","type":"date","required":true},{"name":"安装地点","type":"text","required":true},{"name":"安装人员","type":"text","required":true},{"name":"安装说明","type":"textarea","required":false},{"name":"验收结果","type":"select","required":false,"options":["合格","不合格","待验收"]}]', 2, 1, NOW(), NOW()),
('维修节点', 'maintenance', '产品维修保养记录', '[{"name":"维修日期","type":"date","required":true},{"name":"故障描述","type":"textarea","required":true},{"name":"维修方案","type":"textarea","required":true},{"name":"维修人员","type":"text","required":true},{"name":"更换配件","type":"textarea","required":false},{"name":"维修结果","type":"select","required":false,"options":["已修复","待观察","需返修"]}]', 3, 1, NOW(), NOW());

-- 验证
SELECT 'Tables created:' as info;
SHOW TABLES LIKE '%node%';
SHOW TABLES LIKE '%system_config%';

SELECT 'Default data inserted:' as info;
SELECT COUNT(*) as system_configs_count FROM system_configs;
SELECT COUNT(*) as node_types_count FROM node_types;
