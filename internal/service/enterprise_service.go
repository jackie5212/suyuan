package service

import (
	"fmt"
	"suyuan/internal/database"
	"suyuan/internal/model"
)

// RegisterEnterpriseRequest 企业注册请求
type RegisterEnterpriseRequest struct {
	Name         string `json:"name" binding:"required,max=128"`
	CreditCode   string `json:"credit_code" binding:"required,len=18"`
	Address      string `json:"address" binding:"required,max=255"`
	Contact      string `json:"contact" binding:"required,max=64"`
	Phone        string `json:"phone" binding:"required,len=11"`
	LicenseImage string `json:"license_image"`
	Description  string `json:"description"`
}

// RegisterEnterprise 企业注册
func RegisterEnterprise(userID uint, req *RegisterEnterpriseRequest) (*model.Enterprise, error) {
	// 检查统一社会信用代码是否已存在
	var existingEnterprise model.Enterprise
	result := database.DB.Where("credit_code = ?", req.CreditCode).First(&existingEnterprise)
	if result.Error == nil {
		return nil, fmt.Errorf("该企业已注册")
	}

	// 创建企业（状态为待审核）
	enterprise := model.Enterprise{
		Name:         req.Name,
		CreditCode:   req.CreditCode,
		Address:      req.Address,
		Contact:      req.Contact,
		Phone:        req.Phone,
		LicenseImage: req.LicenseImage,
		Description:  req.Description,
		Status:       model.EnterpriseStatusPending, // 待审核
	}

	if err := database.DB.Create(&enterprise).Error; err != nil {
		return nil, fmt.Errorf("创建企业失败: %v", err)
	}

	// 更新用户的关联企业ID
	user := model.User{}
	if err := database.DB.First(&user, userID).Error; err == nil {
		user.EnterpriseID = &enterprise.ID
		user.Role = model.RoleEnterpriseAdmin // 设置为企业管理员
		database.DB.Save(&user)
	}

	return &enterprise, nil
}

// GetEnterpriseInfo 获取企业信息
func GetEnterpriseInfo(enterpriseID uint) (*model.Enterprise, error) {
	var enterprise model.Enterprise
	if err := database.DB.First(&enterprise, enterpriseID).Error; err != nil {
		return nil, fmt.Errorf("企业不存在")
	}
	return &enterprise, nil
}

// UpdateEnterprise 更新企业信息
func UpdateEnterprise(enterpriseID uint, req *RegisterEnterpriseRequest) (*model.Enterprise, error) {
	var enterprise model.Enterprise
	if err := database.DB.First(&enterprise, enterpriseID).Error; err != nil {
		return nil, fmt.Errorf("企业不存在")
	}

	// 只能更新待审核或已通过的企业
	if enterprise.Status == model.EnterpriseStatusRejected {
		return nil, fmt.Errorf("已拒绝的企业不能修改")
	}

	// 更新字段
	enterprise.Name = req.Name
	enterprise.Address = req.Address
	enterprise.Contact = req.Contact
	enterprise.Phone = req.Phone
	enterprise.LicenseImage = req.LicenseImage
	enterprise.Description = req.Description

	if err := database.DB.Save(&enterprise).Error; err != nil {
		return nil, fmt.Errorf("更新企业失败: %v", err)
	}

	return &enterprise, nil
}

// ApproveEnterprise 审核通过企业（管理员功能）
func ApproveEnterprise(enterpriseID uint) error {
	var enterprise model.Enterprise
	if err := database.DB.First(&enterprise, enterpriseID).Error; err != nil {
		return fmt.Errorf("企业不存在")
	}

	if enterprise.Status != model.EnterpriseStatusPending {
		return fmt.Errorf("只能审核待审核的企业")
	}

	enterprise.Status = model.EnterpriseStatusApproved
	return database.DB.Save(&enterprise).Error
}

// RejectEnterprise 拒绝企业（管理员功能）
func RejectEnterprise(enterpriseID uint) error {
	var enterprise model.Enterprise
	if err := database.DB.First(&enterprise, enterpriseID).Error; err != nil {
		return fmt.Errorf("企业不存在")
	}

	if enterprise.Status != model.EnterpriseStatusPending {
		return fmt.Errorf("只能审核待审核的企业")
	}

	enterprise.Status = model.EnterpriseStatusRejected
	return database.DB.Save(&enterprise).Error
}
