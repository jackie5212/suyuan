package model

import (
	"time"
)

type User struct {
	ID           uint      `json:"id" gorm:"primaryKey"`
	OpenID       string    `json:"openid" gorm:"column:openid;not null;uniqueIndex;size:255"`
	UnionID      string    `json:"unionid" gorm:"column:unionid;size:255"`
	Nickname     string    `json:"nickname" gorm:"column:nickname;default:'';size:128"`
	Avatar       string    `json:"avatar" gorm:"column:avatar;default:'';size:500"`
	Password     string    `json:"-" gorm:"column:password;default:'';size:255"` // 密码不返回给前端
	Role         int       `json:"role" gorm:"column:role;not null;default:3"`
	Phone        string    `json:"phone" gorm:"column:phone;default:'';size:20"`
	EnterpriseID *uint     `json:"enterprise_id" gorm:"column:enterprise_id"`
	CreatedAt    time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt    time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (User) TableName() string {
	return "users"
}

const (
	RoleEnterpriseAdmin = 1 // 企业管理员
	RoleEnterpriseStaff = 2 // 企业员工
	RoleConsumer        = 3 // 消费者
)
