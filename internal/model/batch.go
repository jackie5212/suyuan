package model

import (
	"time"
)

type ProductBatch struct {
	ID          uint       `json:"id" gorm:"primaryKey"`
	ProductID   uint       `json:"product_id" gorm:"column:product_id;not null"`
	BatchNo     string     `json:"batch_no" gorm:"column:batch_no;not null;uniqueIndex"`
	ProduceDate *time.Time `json:"produce_date" gorm:"column:produce_date;not null"`
	ExpireDate  *time.Time `json:"expire_date" gorm:"column:expire_date"`
	Quantity    int        `json:"quantity" gorm:"column:quantity;not null;default:0"`
	QRCode      string     `json:"qr_code" gorm:"column:qr_code;default:''"`
	QRData      string     `json:"qr_data" gorm:"column:qr_data;default:''"`
	Status      int        `json:"status" gorm:"column:status;not null;default:1"`
	CreatedAt   time.Time  `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt   time.Time  `json:"updated_at" gorm:"column:updated_at;not null"`

	// 关联
	Product Product `json:"product,omitempty" gorm:"foreignKey:ProductID"`
}

func (ProductBatch) TableName() string {
	return "product_batches"
}

const (
	BatchStatusDisabled = 0 // 禁用
	BatchStatusEnabled  = 1 // 启用
)
