package model

import (
	"time"
)

type Product struct {
	ID           uint      `json:"id" gorm:"primaryKey"`
	EnterpriseID uint      `json:"enterprise_id" gorm:"column:enterprise_id;not null"`
	CategoryID   uint      `json:"category_id" gorm:"column:category_id;not null;default:0"`
	Name         string    `json:"name" gorm:"column:name;not null"`
	Spec         string    `json:"spec" gorm:"column:spec;default:''"`
	Images       string    `json:"images" gorm:"column:images;type:text"`
	Description  string    `json:"description" gorm:"column:description;type:text"`
	CustomData   string    `json:"custom_data" gorm:"column:custom_data;type:text;default:'{}'"` // JSON格式的自定义数据
	Status       int       `json:"status" gorm:"column:status;not null;default:1"`
	CreatedAt    time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt    time.Time `json:"updated_at" gorm:"column:updated_at;not null"`

	// 关联
	Enterprise Enterprise `json:"enterprise,omitempty" gorm:"foreignKey:EnterpriseID"`
	Category   Category   `json:"category,omitempty" gorm:"foreignKey:CategoryID"`
}

func (Product) TableName() string {
	return "products"
}

const (
	ProductStatusOffline = 0 // 下架
	ProductStatusOnline  = 1 // 上架
)
