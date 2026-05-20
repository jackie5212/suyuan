package service

import (
	"fmt"
	"suyuan/internal/database"
	"suyuan/internal/model"
)

// CreateCategoryRequest 创建分类请求
type CreateCategoryRequest struct {
	Name         string `json:"name" binding:"required,max=64"`
	ParentID     uint   `json:"parent_id"`
	SortOrder    int    `json:"sort_order"`
	ConfigFields string `json:"config_fields"` // JSON格式的自定义字段配置
}

// CreateCategory 创建产品分类
func CreateCategory(req *CreateCategoryRequest) (*model.Category, error) {
	category := &model.Category{
		Name:         req.Name,
		ParentID:     req.ParentID,
		SortOrder:    req.SortOrder,
		ConfigFields: req.ConfigFields,
	}

	if err := database.DB.Create(category).Error; err != nil {
		return nil, fmt.Errorf("创建分类失败: %v", err)
	}
	return category, nil
}

// UpdateCategoryRequest 更新分类请求
type UpdateCategoryRequest struct {
	Name         string `json:"name" binding:"required,max=64"`
	ParentID     uint   `json:"parent_id"`
	SortOrder    int    `json:"sort_order"`
	ConfigFields string `json:"config_fields"` // JSON格式的自定义字段配置
}

// UpdateCategory 更新产品分类
func UpdateCategory(id uint, req *UpdateCategoryRequest) (*model.Category, error) {
	var category model.Category
	if err := database.DB.First(&category, id).Error; err != nil {
		return nil, fmt.Errorf("分类不存在")
	}

	category.Name = req.Name
	category.ParentID = req.ParentID
	category.SortOrder = req.SortOrder
	if req.ConfigFields != "" {
		category.ConfigFields = req.ConfigFields
	}

	if err := database.DB.Save(&category).Error; err != nil {
		return nil, fmt.Errorf("更新分类失败: %v", err)
	}
	return &category, nil
}

// DeleteCategory 删除产品分类
func DeleteCategory(id uint) error {
	// 检查是否有产品使用此分类
	var count int64
	database.DB.Model(&model.Product{}).Where("category_id = ?", id).Count(&count)
	if count > 0 {
		return fmt.Errorf("该分类下还有产品，无法删除")
	}

	if err := database.DB.Delete(&model.Category{}, id).Error; err != nil {
		return fmt.Errorf("删除分类失败: %v", err)
	}
	return nil
}
