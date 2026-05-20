package model

import (
	"time"
)

// SystemConfig 系统配置模型
type SystemConfig struct {
	ID          uint      `json:"id" gorm:"primaryKey"`
	ConfigKey   string    `json:"config_key" gorm:"column:config_key;uniqueIndex;not null;size:64"` // 配置键
	ConfigValue string    `json:"config_value" gorm:"column:config_value;type:text"`                // 配置值
	Description string    `json:"description" gorm:"column:description;size:255"`                   // 配置描述
	CreatedAt   time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt   time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (SystemConfig) TableName() string {
	return "system_configs"
}

// 系统配置键常量
const (
	ConfigKeyProjectName = "project_name" // 项目名称
	ConfigKeyProjectLogo = "project_logo" // 项目Logo
	ConfigKeyCopyright   = "copyright"    // 版权信息
)
