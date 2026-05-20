-- 产品溯源系统数据库初始化脚本

CREATE DATABASE IF NOT EXISTS suyuan DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE suyuan;

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    openid VARCHAR(128) NOT NULL UNIQUE COMMENT '微信openid',
    unionid VARCHAR(128) DEFAULT NULL COMMENT '微信unionid',
    nickname VARCHAR(64) DEFAULT '' COMMENT '昵称',
    avatar VARCHAR(255) DEFAULT '' COMMENT '头像',
    role TINYINT NOT NULL DEFAULT 3 COMMENT '角色: 1-企业管理员, 2-企业员工, 3-消费者',
    phone VARCHAR(20) DEFAULT '' COMMENT '手机号',
    enterprise_id BIGINT DEFAULT NULL COMMENT '关联企业ID',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_openid (openid),
    INDEX idx_enterprise_id (enterprise_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 企业表
CREATE TABLE IF NOT EXISTS enterprises (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(128) NOT NULL COMMENT '企业名称',
    credit_code VARCHAR(32) NOT NULL UNIQUE COMMENT '统一社会信用代码',
    address VARCHAR(255) DEFAULT '' COMMENT '企业地址',
    contact VARCHAR(64) DEFAULT '' COMMENT '联系人',
    phone VARCHAR(20) DEFAULT '' COMMENT '联系电话',
    license_image VARCHAR(255) DEFAULT '' COMMENT '营业执照图片',
    description TEXT COMMENT '企业简介',
    status TINYINT NOT NULL DEFAULT 0 COMMENT '状态: 0-待审核, 1-已通过, 2-已拒绝',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_credit_code (credit_code),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='企业表';

-- 产品分类表
CREATE TABLE IF NOT EXISTS categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(64) NOT NULL COMMENT '分类名称',
    parent_id BIGINT NOT NULL DEFAULT 0 COMMENT '父分类ID',
    sort_order INT NOT NULL DEFAULT 0 COMMENT '排序',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_parent_id (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='产品分类表';

-- 产品表
CREATE TABLE IF NOT EXISTS products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enterprise_id BIGINT NOT NULL COMMENT '企业ID',
    category_id BIGINT NOT NULL DEFAULT 0 COMMENT '分类ID',
    name VARCHAR(128) NOT NULL COMMENT '产品名称',
    spec VARCHAR(128) DEFAULT '' COMMENT '规格型号',
    images TEXT COMMENT '产品图片,JSON数组',
    description TEXT COMMENT '产品描述',
    status TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 0-下架, 1-上架',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_enterprise_id (enterprise_id),
    INDEX idx_category_id (category_id),
    FOREIGN KEY (enterprise_id) REFERENCES enterprises(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='产品表';

-- 产品批次表
CREATE TABLE IF NOT EXISTS product_batches (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL COMMENT '产品ID',
    batch_no VARCHAR(64) NOT NULL UNIQUE COMMENT '批次号',
    produce_date DATE NOT NULL COMMENT '生产日期',
    expire_date DATE DEFAULT NULL COMMENT '过期日期',
    quantity INT NOT NULL DEFAULT 0 COMMENT '数量',
    qr_code VARCHAR(255) DEFAULT '' COMMENT '二维码图片路径',
    qr_data VARCHAR(255) DEFAULT '' COMMENT '二维码数据',
    status TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 0-禁用, 1-启用',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_product_id (product_id),
    INDEX idx_batch_no (batch_no),
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='产品批次表';

-- 溯源节点表
CREATE TABLE IF NOT EXISTS trace_nodes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    batch_id BIGINT NOT NULL COMMENT '批次ID',
    node_type VARCHAR(32) NOT NULL COMMENT '节点类型: production-生产, processing-加工, storage-仓储, logistics-物流, sales-销售',
    node_name VARCHAR(128) NOT NULL COMMENT '节点名称',
    operator VARCHAR(64) DEFAULT '' COMMENT '操作人',
    location VARCHAR(255) DEFAULT '' COMMENT '地点',
    latitude DECIMAL(10, 7) DEFAULT NULL COMMENT '纬度',
    longitude DECIMAL(10, 7) DEFAULT NULL COMMENT '经度',
    images TEXT COMMENT '图片,JSON数组',
    data_json JSON COMMENT '扩展数据',
    description TEXT COMMENT '描述',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_batch_id (batch_id),
    INDEX idx_node_type (node_type),
    FOREIGN KEY (batch_id) REFERENCES product_batches(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='溯源节点表';

-- 检测报告表
CREATE TABLE IF NOT EXISTS quality_reports (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    batch_id BIGINT NOT NULL COMMENT '批次ID',
    report_no VARCHAR(64) NOT NULL UNIQUE COMMENT '报告编号',
    report_type VARCHAR(64) DEFAULT '' COMMENT '报告类型',
    testing_org VARCHAR(128) DEFAULT '' COMMENT '检测机构',
    report_file VARCHAR(255) DEFAULT '' COMMENT '报告文件路径',
    result VARCHAR(32) NOT NULL DEFAULT '合格' COMMENT '检测结果: 合格/不合格',
    issued_date DATE NOT NULL COMMENT '出具日期',
    description TEXT COMMENT '报告说明',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_batch_id (batch_id),
    INDEX idx_report_no (report_no),
    FOREIGN KEY (batch_id) REFERENCES product_batches(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='检测报告表';

-- 扫码记录表
CREATE TABLE IF NOT EXISTS scan_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    batch_id BIGINT NOT NULL COMMENT '批次ID',
    user_id BIGINT DEFAULT NULL COMMENT '用户ID',
    scan_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '扫码时间',
    location VARCHAR(255) DEFAULT '' COMMENT '扫码地点',
    latitude DECIMAL(10, 7) DEFAULT NULL COMMENT '纬度',
    longitude DECIMAL(10, 7) DEFAULT NULL COMMENT '经度',
    device_info VARCHAR(255) DEFAULT '' COMMENT '设备信息',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_batch_id (batch_id),
    INDEX idx_user_id (user_id),
    INDEX idx_scan_time (scan_time),
    FOREIGN KEY (batch_id) REFERENCES product_batches(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='扫码记录表';

-- 操作日志表
CREATE TABLE IF NOT EXISTS operation_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT DEFAULT NULL COMMENT '用户ID',
    operation VARCHAR(128) NOT NULL COMMENT '操作描述',
    module VARCHAR(64) NOT NULL COMMENT '模块',
    ip_address VARCHAR(64) DEFAULT '' COMMENT 'IP地址',
    request_data JSON COMMENT '请求数据',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- 插入默认分类数据
INSERT INTO categories (name, parent_id, sort_order) VALUES
('农产品', 0, 1),
('食品', 0, 2),
('工业品', 0, 3),
('药品', 0, 4),
('其他', 0, 5);
