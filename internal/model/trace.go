package model

import (
	"database/sql/driver"
	"encoding/json"
	"time"
)

type TraceNode struct {
	ID          uint      `json:"id" gorm:"primaryKey"`
	BatchID     uint      `json:"batch_id" gorm:"column:batch_id;not null"`
	NodeType    string    `json:"node_type" gorm:"column:node_type;not null"`
	NodeName    string    `json:"node_name" gorm:"column:node_name;not null"`
	Operator    string    `json:"operator" gorm:"column:operator;default:''"`
	Location    string    `json:"location" gorm:"column:location;default:''"`
	Latitude    *float64  `json:"latitude" gorm:"column:latitude;type:decimal(10,7)"`
	Longitude   *float64  `json:"longitude" gorm:"column:longitude;type:decimal(10,7)"`
	Images      string    `json:"images" gorm:"column:images;type:text"`
	DataJSON    JSON      `json:"data_json" gorm:"column:data_json;type:json"`
	Description string    `json:"description" gorm:"column:description;type:text"`
	CreatedAt   time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt   time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (TraceNode) TableName() string {
	return "trace_nodes"
}

const (
	NodeTypeProduction = "production" // 生产
	NodeTypeProcessing = "processing" // 加工
	NodeTypeStorage    = "storage"    // 仓储
	NodeTypeLogistics  = "logistics"  // 物流
	NodeTypeSales      = "sales"      // 销售
)

// JSON 类型用于处理JSON字段
type JSON map[string]interface{}

func (j JSON) Value() (driver.Value, error) {
	if j == nil {
		return nil, nil
	}
	return json.Marshal(j)
}

func (j *JSON) Scan(value interface{}) error {
	if value == nil {
		*j = nil
		return nil
	}
	bytes, ok := value.([]byte)
	if !ok {
		return nil
	}
	return json.Unmarshal(bytes, j)
}
