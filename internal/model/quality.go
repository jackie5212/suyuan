package model

import (
	"time"
)

type QualityReport struct {
	ID          uint       `json:"id" gorm:"primaryKey"`
	BatchID     uint       `json:"batch_id" gorm:"column:batch_id;not null"`
	ReportNo    string     `json:"report_no" gorm:"column:report_no;not null;uniqueIndex"`
	ReportType  string     `json:"report_type" gorm:"column:report_type;default:''"`
	TestingOrg  string     `json:"testing_org" gorm:"column:testing_org;default:''"`
	ReportFile  string     `json:"report_file" gorm:"column:report_file;default:''"`
	Result      string     `json:"result" gorm:"column:result;not null;default:'合格'"`
	IssuedDate  *time.Time `json:"issued_date" gorm:"column:issued_date;not null"`
	Description string     `json:"description" gorm:"column:description;type:text"`
	CreatedAt   time.Time  `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt   time.Time  `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (QualityReport) TableName() string {
	return "quality_reports"
}
