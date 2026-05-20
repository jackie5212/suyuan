package handler

import (
	"strconv"
	"suyuan/internal/database"
	"suyuan/internal/model"
	"suyuan/internal/service"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

// CreateProduct 创建产品
func CreateProduct(c *gin.Context) {
	userID, _ := c.Get("user_id")

	var req service.CreateProductRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	product, err := service.CreateProduct(userID.(uint), &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, product)
}

// GetProductList 获取产品列表
func GetProductList(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))

	userID, _ := c.Get("user_id")
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		utils.NotFound(c, "用户不存在")
		return
	}

	var enterpriseID uint
	if user.EnterpriseID != nil {
		enterpriseID = *user.EnterpriseID
	}

	products, total, err := service.GetProductList(enterpriseID, page, pageSize)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"list":      products,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	})
}

func GetProductDetail(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)

	product, err := service.GetProductByID(uint(id))
	if err != nil {
		utils.NotFound(c, err.Error())
		return
	}

	utils.Success(c, product)
}

// UpdateProduct 更新产品
func UpdateProduct(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)
	userID, _ := c.Get("user_id")

	var req service.UpdateProductRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	product, err := service.UpdateProduct(userID.(uint), uint(id), &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, product)
}

// DeleteProduct 删除产品
func DeleteProduct(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)
	userID, _ := c.Get("user_id")

	if err := service.DeleteProduct(userID.(uint), uint(id)); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nil)
}

func GetCategories(c *gin.Context) {
	categories, err := service.GetCategories()
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, categories)
}
