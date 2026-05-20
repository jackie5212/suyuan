package model

import (
	"time"
)

// NodeType 节点类型模型（在系统设置中配置）
type NodeType struct {
	ID           uint      `json:"id" gorm:"primaryKey"`
	Name         string    `json:"name" gorm:"column:name;not null;size:64"`              // 节点名称，如"生产节点"
	Code         string    `json:"code" gorm:"column:code;uniqueIndex;not null;size:32"`  // 节点代码，如"production"
	Description  string    `json:"description" gorm:"column:description;size:500"`        // 节点描述
	ConfigFields string    `json:"config_fields" gorm:"column:config_fields;type:text"`   // JSON格式的自定义字段配置
	SortOrder    int       `json:"sort_order" gorm:"column:sort_order;not null;default:0"` // 排序
	IsActive     bool      `json:"is_active" gorm:"column:is_active;not null;default:true"` // 是否启用
	CreatedAt    time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt    time.Time `json:"updated_at" gorm:"column:updated_at;not null"`
}

func (NodeType) TableName() string {
	return "node_types"
}

// ProductNode 产品节点实例模型（每个产品的具体节点数据）
type ProductNode struct {
	ID         uint      `json:"id" gorm:"primaryKey"`
	ProductID  uint      `json:"product_id" gorm:"column:product_id;not null;index"` // 关联的产品
	NodeTypeID uint      `json:"node_type_id" gorm:"column:node_type_id;not null;index"` // 节点类型
	NodeData   string    `json:"node_data" gorm:"column:node_data;type:text"`        // JSON格式的实际数据
	CreatedBy  uint      `json:"created_by" gorm:"column:created_by"`                // 创建人ID
	CreatedAt  time.Time `json:"created_at" gorm:"column:created_at;not null"`
	UpdatedAt  time.Time `json:"updated_at" gorm:"column:updated_at;not null"`

	NodeType NodeType `json:"node_type,omitempty" gorm:"foreignKey:NodeTypeID"`
}

func (ProductNode) TableName() string {
	return "product_nodes"
}
