package model

import (
	"time"
)

type Category struct {
	ID          uint      `json:"id" gorm:"primaryKey"`
	Name        string    `json:"name" gorm:"column:name;not null"`
	ParentID    uint      `json:"parent_id" gorm:"column:parent_id;not null;default:0"`
	SortOrder   int       `json:"sort_order" gorm:"column:sort_order;not null;default:0"`
	ConfigFields string   `json:"config_fields" gorm:"column:config_fields;type:text;default:'[]'"` // JSON格式的自定义字段配置
	CreatedAt   time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt   time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (Category) TableName() string {
	return "categories"
}
