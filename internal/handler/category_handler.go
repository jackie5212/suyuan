package handler

import (
	"strconv"
	"suyuan/internal/service"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

// CreateCategory 创建产品分类
func CreateCategory(c *gin.Context) {
	var req service.CreateCategoryRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	category, err := service.CreateCategory(&req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, category)
}

// UpdateCategory 更新产品分类
func UpdateCategory(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)

	var req service.UpdateCategoryRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	category, err := service.UpdateCategory(uint(id), &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, category)
}

// DeleteCategory 删除产品分类
func DeleteCategory(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)

	if err := service.DeleteCategory(uint(id)); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"message": "删除成功",
	})
}
