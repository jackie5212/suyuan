package model

import (
	"time"
)

type Enterprise struct {
	ID           uint      `json:"id" gorm:"primaryKey"`
	Name         string    `json:"name" gorm:"column:name;not null"`
	CreditCode   string    `json:"credit_code" gorm:"column:credit_code;not null;uniqueIndex"`
	Address      string    `json:"address" gorm:"column:address;default:''"`
	Contact      string    `json:"contact" gorm:"column:contact;default:''"`
	Phone        string    `json:"phone" gorm:"column:phone;default:''"`
	LicenseImage string    `json:"license_image" gorm:"column:license_image;default:''"`
	Description  string    `json:"description" gorm:"column:description"`
	Status       int       `json:"status" gorm:"column:status;not null;default:0"`
	CreatedAt    time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt    time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (Enterprise) TableName() string {
	return "enterprises"
}

const (
	EnterpriseStatusPending  = 0 // 待审核
	EnterpriseStatusApproved = 1 // 已通过
	EnterpriseStatusRejected = 2 // 已拒绝
)
