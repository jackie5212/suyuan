package model

import (
	"time"
)

type ScanLog struct {
	ID         uint      `json:"id" gorm:"primaryKey"`
	BatchID    uint      `json:"batch_id" gorm:"column:batch_id;not null"`
	UserID     *uint     `json:"user_id" gorm:"column:user_id"`
	ScanTime   time.Time `json:"scan_time" gorm:"column:scan_time;not null"`
	Location   string    `json:"location" gorm:"column:location;default:''"`
	Latitude   *float64  `json:"latitude" gorm:"column:latitude;type:decimal(10,7)"`
	Longitude  *float64  `json:"longitude" gorm:"column:longitude;type:decimal(10,7)"`
	DeviceInfo string    `json:"device_info" gorm:"column:device_info;default:''"`
	CreatedAt  time.Time `json:"created_at" gorm:"column:created_at;not null"`
}

func (ScanLog) TableName() string {
	return "scan_logs"
}
