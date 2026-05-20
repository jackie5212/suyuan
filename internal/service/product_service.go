package service

import (
	"fmt"
	"suyuan/internal/database"
	"suyuan/internal/model"
)

// CreateProductRequest 创建产品请求
type CreateProductRequest struct {
	CategoryID   uint   `json:"category_id" binding:"required"`
	Name         string `json:"name" binding:"required,max=128"`
	Spec         string `json:"spec"`
	Images       string `json:"images"`
	Description  string `json:"description"`
	CustomData   string `json:"custom_data"` // JSON格式的自定义数据
	Status       int    `json:"status"`
}

func CreateProduct(userID uint, req *CreateProductRequest) (*model.Product, error) {
	// 获取用户信息，验证企业关联
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		return nil, fmt.Errorf("用户不存在")
	}

	if user.EnterpriseID == nil {
		return nil, fmt.Errorf("请先注册或关联企业")
	}

	// 验证分类是否存在
	var category model.Category
	if err := database.DB.First(&category, req.CategoryID).Error; err != nil {
		return nil, fmt.Errorf("产品分类不存在")
	}

	product := &model.Product{
		EnterpriseID: *user.EnterpriseID,
		CategoryID:   req.CategoryID,
		Name:         req.Name,
		Spec:         req.Spec,
		Images:       req.Images,
		Description:  req.Description,
		CustomData:   req.CustomData,
		Status:       req.Status,
	}

	if product.Status == 0 {
		product.Status = model.ProductStatusOnline // 默认上架
	}

	if err := database.DB.Create(product).Error; err != nil {
		return nil, fmt.Errorf("创建产品失败: %v", err)
	}
	return product, nil
}

func GetProductList(enterpriseID uint, page, pageSize int) ([]model.Product, int64, error) {
	var products []model.Product
	var total int64

	query := database.DB.Model(&model.Product{})

	if enterpriseID > 0 {
		query = query.Where("enterprise_id = ?", enterpriseID)
	}

	query.Count(&total)

	offset := (page - 1) * pageSize
	if err := query.Preload("Category").Offset(offset).Limit(pageSize).Order("created_at DESC").Find(&products).Error; err != nil {
		return nil, 0, fmt.Errorf("查询产品列表失败: %v", err)
	}

	return products, total, nil
}

func GetProductByID(id uint) (*model.Product, error) {
	var product model.Product
	if err := database.DB.Preload("Category").First(&product, id).Error; err != nil {
		return nil, fmt.Errorf("产品不存在")
	}
	return &product, nil
}

// UpdateProductRequest 更新产品请求
type UpdateProductRequest struct {
	CategoryID   uint   `json:"category_id" binding:"required"`
	Name         string `json:"name" binding:"required,max=128"`
	Spec         string `json:"spec"`
	Images       string `json:"images"`
	Description  string `json:"description"`
	CustomData   string `json:"custom_data"` // JSON格式的自定义数据
	Status       int    `json:"status"`
}

func UpdateProduct(userID uint, productID uint, req *UpdateProductRequest) (*model.Product, error) {
	// 获取产品信息
	var product model.Product
	if err := database.DB.First(&product, productID).Error; err != nil {
		return nil, fmt.Errorf("产品不存在")
	}

	// 验证权限：只能修改自己企业的产品
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		return nil, fmt.Errorf("用户不存在")
	}

	if user.EnterpriseID == nil || *user.EnterpriseID != product.EnterpriseID {
		return nil, fmt.Errorf("无权操作此产品")
	}

	// 验证分类是否存在
	var category model.Category
	if err := database.DB.First(&category, req.CategoryID).Error; err != nil {
		return nil, fmt.Errorf("产品分类不存在")
	}

	// 更新字段
	product.CategoryID = req.CategoryID
	product.Name = req.Name
	product.Spec = req.Spec
	product.Images = req.Images
	product.Description = req.Description
	if req.CustomData != "" {
		product.CustomData = req.CustomData
	}
	product.Status = req.Status

	if err := database.DB.Save(&product).Error; err != nil {
		return nil, fmt.Errorf("更新产品失败: %v", err)
	}
	return &product, nil
}

func DeleteProduct(userID uint, id uint) error {
	// 获取产品信息
	var product model.Product
	if err := database.DB.First(&product, id).Error; err != nil {
		return fmt.Errorf("产品不存在")
	}

	// 验证权限：只能删除自己企业的产品
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		return fmt.Errorf("用户不存在")
	}

	if user.EnterpriseID == nil || *user.EnterpriseID != product.EnterpriseID {
		return fmt.Errorf("无权删除此产品")
	}

	if err := database.DB.Delete(&model.Product{}, id).Error; err != nil {
		return fmt.Errorf("删除产品失败: %v", err)
	}
	return nil
}

func GetCategories() ([]model.Category, error) {
	var categories []model.Category
	if err := database.DB.Order("sort_order ASC").Find(&categories).Error; err != nil {
		return nil, fmt.Errorf("查询分类失败: %v", err)
	}
	return categories, nil
}
