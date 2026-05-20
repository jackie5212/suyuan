package service

import (
	"encoding/json"
	"fmt"
	"log"
	"suyuan/internal/database"
	"suyuan/internal/model"
)

// GetNodeTypes 获取所有节点类型
func GetNodeTypes() ([]model.NodeType, error) {
	var nodeTypes []model.NodeType
	if err := database.DB.Where("is_active = ?", true).Order("sort_order ASC").Find(&nodeTypes).Error; err != nil {
		return nil, fmt.Errorf("查询节点类型失败: %v", err)
	}
	return nodeTypes, nil
}

// CreateNodeType 创建节点类型
type CreateNodeTypeRequest struct {
	Name         string `json:"name" binding:"required,max=64"`
	Code         string `json:"code" binding:"required,max=32"`
	Description  string `json:"description"`
	ConfigFields string `json:"config_fields"` // JSON格式的字段配置
	SortOrder    int    `json:"sort_order"`
}

func CreateNodeType(req *CreateNodeTypeRequest) (*model.NodeType, error) {
	// 检查代码是否已存在
	var count int64
	database.DB.Model(&model.NodeType{}).Where("code = ?", req.Code).Count(&count)
	if count > 0 {
		return nil, fmt.Errorf("节点代码已存在")
	}

	nodeType := &model.NodeType{
		Name:         req.Name,
		Code:         req.Code,
		Description:  req.Description,
		ConfigFields: req.ConfigFields,
		SortOrder:    req.SortOrder,
		IsActive:     true,
	}

	if err := database.DB.Create(nodeType).Error; err != nil {
		return nil, fmt.Errorf("创建节点类型失败: %v", err)
	}
	return nodeType, nil
}

// UpdateNodeType 更新节点类型
type UpdateNodeTypeRequest struct {
	Name         string `json:"name" binding:"required,max=64"`
	Description  string `json:"description"`
	ConfigFields string `json:"config_fields"`
	SortOrder    int    `json:"sort_order"`
	IsActive     *bool  `json:"is_active"`
}

func UpdateNodeType(id uint, req *UpdateNodeTypeRequest) (*model.NodeType, error) {
	var nodeType model.NodeType
	if err := database.DB.First(&nodeType, id).Error; err != nil {
		return nil, fmt.Errorf("节点类型不存在")
	}

	nodeType.Name = req.Name
	nodeType.Description = req.Description
	if req.ConfigFields != "" {
		nodeType.ConfigFields = req.ConfigFields
	}
	nodeType.SortOrder = req.SortOrder
	if req.IsActive != nil {
		nodeType.IsActive = *req.IsActive
	}

	if err := database.DB.Save(&nodeType).Error; err != nil {
		return nil, fmt.Errorf("更新节点类型失败: %v", err)
	}
	return &nodeType, nil
}

// DeleteNodeType 删除节点类型
func DeleteNodeType(id uint) error {
	// 检查是否有产品使用该节点类型
	var count int64
	database.DB.Model(&model.ProductNode{}).Where("node_type_id = ?", id).Count(&count)
	if count > 0 {
		return fmt.Errorf("该节点类型已被产品使用，无法删除")
	}

	if err := database.DB.Delete(&model.NodeType{}, id).Error; err != nil {
		return fmt.Errorf("删除节点类型失败: %v", err)
	}
	return nil
}

// InitDefaultNodeTypes 初始化默认节点类型
func InitDefaultNodeTypes() {
	// 先确保表存在
	if !database.DB.Migrator().HasTable(&model.NodeType{}) {
		log.Println("node_types 表不存在，跳过初始化")
		return
	}
	
	defaultTypes := []struct {
		Name         string
		Code         string
		Description  string
		ConfigFields string
		SortOrder    int
	}{
		{
			Name:        "生产节点",
			Code:        "production",
			Description: "产品生产过程中的信息记录",
			ConfigFields: `[
				{"name":"生产日期","type":"date","required":true},
				{"name":"生产批次","type":"text","required":true},
				{"name":"测试过程","type":"textarea","required":false},
				{"name":"检验报告","type":"textarea","required":false},
				{"name":"质检员","type":"text","required":false}
			]`,
			SortOrder: 1,
		},
		{
			Name:        "安装节点",
			Code:        "installation",
			Description: "产品安装调试过程记录",
			ConfigFields: `[
				{"name":"安装日期","type":"date","required":true},
				{"name":"安装地点","type":"text","required":true},
				{"name":"安装人员","type":"text","required":true},
				{"name":"安装说明","type":"textarea","required":false},
				{"name":"验收结果","type":"select","required":false,"options":["合格","不合格","待验收"]}
			]`,
			SortOrder: 2,
		},
		{
			Name:        "维修节点",
			Code:        "maintenance",
			Description: "产品维修保养记录",
			ConfigFields: `[
				{"name":"维修日期","type":"date","required":true},
				{"name":"故障描述","type":"textarea","required":true},
				{"name":"维修方案","type":"textarea","required":true},
				{"name":"维修人员","type":"text","required":true},
				{"name":"更换配件","type":"textarea","required":false},
				{"name":"维修结果","type":"select","required":false,"options":["已修复","待观察","需返修"]}
			]`,
			SortOrder: 3,
		},
	}

	for _, nt := range defaultTypes {
		var count int64
		database.DB.Model(&model.NodeType{}).Where("code = ?", nt.Code).Count(&count)
		if count == 0 {
			nodeType := &model.NodeType{
				Name:         nt.Name,
				Code:         nt.Code,
				Description:  nt.Description,
				ConfigFields: nt.ConfigFields,
				SortOrder:    nt.SortOrder,
				IsActive:     true,
			}
			database.DB.Create(nodeType)
		}
	}
}

// GetProductNodes 获取产品的所有节点
func GetProductNodes(productID uint) ([]model.ProductNode, error) {
	var nodes []model.ProductNode
	if err := database.DB.Preload("NodeType").Where("product_id = ?", productID).Order("created_at DESC").Find(&nodes).Error; err != nil {
		return nil, fmt.Errorf("查询产品节点失败: %v", err)
	}
	return nodes, nil
}

// CreateProductNode 创建产品节点
type CreateProductNodeRequest struct {
	ProductID  uint   `json:"product_id" binding:"required"`
	NodeTypeID uint   `json:"node_type_id" binding:"required"`
	NodeData   string `json:"node_data"` // JSON格式的数据
	CreatedBy  uint   `json:"created_by"`
}

func CreateProductNode(req *CreateProductNodeRequest) (*model.ProductNode, error) {
	// 验证节点数据是否为有效JSON
	if req.NodeData != "" {
		var js interface{}
		if err := json.Unmarshal([]byte(req.NodeData), &js); err != nil {
			return nil, fmt.Errorf("节点数据格式错误: %v", err)
		}
	}

	node := &model.ProductNode{
		ProductID:  req.ProductID,
		NodeTypeID: req.NodeTypeID,
		NodeData:   req.NodeData,
		CreatedBy:  req.CreatedBy,
	}

	if err := database.DB.Create(node).Error; err != nil {
		return nil, fmt.Errorf("创建产品节点失败: %v", err)
	}

	// 预加载节点类型
	database.DB.Preload("NodeType").First(node, node.ID)
	return node, nil
}

// UpdateProductNode 更新产品节点
type UpdateProductNodeRequest struct {
	NodeData string `json:"node_data"`
}

func UpdateProductNode(id uint, req *UpdateProductNodeRequest) (*model.ProductNode, error) {
	var node model.ProductNode
	if err := database.DB.Preload("NodeType").First(&node, id).Error; err != nil {
		return nil, fmt.Errorf("产品节点不存在")
	}

	// 验证节点数据
	if req.NodeData != "" {
		var js interface{}
		if err := json.Unmarshal([]byte(req.NodeData), &js); err != nil {
			return nil, fmt.Errorf("节点数据格式错误: %v", err)
		}
		node.NodeData = req.NodeData
	}

	if err := database.DB.Save(&node).Error; err != nil {
		return nil, fmt.Errorf("更新产品节点失败: %v", err)
	}
	return &node, nil
}

// DeleteProductNode 删除产品节点
func DeleteProductNode(id uint) error {
	if err := database.DB.Delete(&model.ProductNode{}, id).Error; err != nil {
		return fmt.Errorf("删除产品节点失败: %v", err)
	}
	return nil
}
