package handler

import (
	"suyuan/internal/database"
	"suyuan/internal/model"
	"suyuan/internal/service"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

// RegisterEnterprise 企业注册
func RegisterEnterprise(c *gin.Context) {
	userID, _ := c.Get("user_id")

	var req service.RegisterEnterpriseRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	enterprise, err := service.RegisterEnterprise(userID.(uint), &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"enterprise": enterprise,
		"message":    "企业注册成功，等待审核",
	})
}

// GetEnterpriseInfo 获取企业信息
func GetEnterpriseInfo(c *gin.Context) {
	userID, _ := c.Get("user_id")

	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		utils.NotFound(c, "用户不存在")
		return
	}

	if user.EnterpriseID == nil {
		utils.NotFound(c, "未关联企业")
		return
	}

	enterprise, err := service.GetEnterpriseInfo(*user.EnterpriseID)
	if err != nil {
		utils.NotFound(c, err.Error())
		return
	}

	utils.Success(c, enterprise)
}

// UpdateEnterprise 更新企业信息
func UpdateEnterprise(c *gin.Context) {
	userID, _ := c.Get("user_id")

	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		utils.NotFound(c, "用户不存在")
		return
	}

	if user.EnterpriseID == nil || user.Role != model.RoleEnterpriseAdmin {
		utils.Forbidden(c, "无权操作")
		return
	}

	var req service.RegisterEnterpriseRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	enterprise, err := service.UpdateEnterprise(*user.EnterpriseID, &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, enterprise)
}

// ApproveEnterprise 审核通过企业（管理员功能）
func ApproveEnterprise(c *gin.Context) {
	userID, _ := c.Get("user_id")

	// 验证是否为超级管理员
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		utils.NotFound(c, "用户不存在")
		return
	}

	if user.Role != 1 { // 假设 role=1 为管理员
		utils.Forbidden(c, "无权操作")
		return
	}

	var req struct {
		EnterpriseID uint `json:"enterprise_id" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := service.ApproveEnterprise(req.EnterpriseID); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"message": "企业审核通过",
	})
}

// RejectEnterprise 拒绝企业（管理员功能）
func RejectEnterprise(c *gin.Context) {
	userID, _ := c.Get("user_id")

	// 验证是否为超级管理员
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		utils.NotFound(c, "用户不存在")
		return
	}

	if user.Role != 1 {
		utils.Forbidden(c, "无权操作")
		return
	}

	var req struct {
		EnterpriseID uint   `json:"enterprise_id" binding:"required"`
		Reason       string `json:"reason"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := service.RejectEnterprise(req.EnterpriseID); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"message": "企业已拒绝",
		"reason":  req.Reason,
	})
}
