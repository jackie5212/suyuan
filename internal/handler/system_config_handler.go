package handler

import (
	"suyuan/internal/service"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

// GetSystemConfigs 获取所有系统配置
func GetSystemConfigs(c *gin.Context) {
	configs, err := service.GetAllSystemConfigs()
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, configs)
}

// UpdateSystemConfig 更新系统配置
func UpdateSystemConfig(c *gin.Context) {
	var req struct {
		Key   string `json:"key" binding:"required"`
		Value string `json:"value" binding:"required"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := service.UpdateSystemConfig(req.Key, req.Value); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"message": "配置更新成功",
	})
}
