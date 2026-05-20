package handler

import (
	"suyuan/internal/middleware"
	"suyuan/internal/service"
	"suyuan/internal/utils"
	"strconv"

	"github.com/gin-gonic/gin"
)

// GetNodeTypes 获取所有节点类型
func GetNodeTypes(c *gin.Context) {
	nodeTypes, err := service.GetNodeTypes()
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}
	utils.Success(c, nodeTypes)
}

// CreateNodeType 创建节点类型
func CreateNodeType(c *gin.Context) {
	var req service.CreateNodeTypeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	nodeType, err := service.CreateNodeType(&req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nodeType)
}

// UpdateNodeType 更新节点类型
func UpdateNodeType(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		utils.BadRequest(c, "无效的ID")
		return
	}

	var req service.UpdateNodeTypeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	nodeType, err := service.UpdateNodeType(uint(id), &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nodeType)
}

// DeleteNodeType 删除节点类型
func DeleteNodeType(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		utils.BadRequest(c, "无效的ID")
		return
	}

	if err := service.DeleteNodeType(uint(id)); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{"message": "删除成功"})
}

// GetProductNodes 获取产品的所有节点
func GetProductNodes(c *gin.Context) {
	productIDStr := c.Param("product_id")
	productID, err := strconv.ParseUint(productIDStr, 10, 32)
	if err != nil {
		utils.BadRequest(c, "无效的产品ID")
		return
	}

	nodes, err := service.GetProductNodes(uint(productID))
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nodes)
}

// CreateProductNode 创建产品节点
func CreateProductNode(c *gin.Context) {
	var req service.CreateProductNodeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	// 从JWT中获取用户ID
	user := middleware.GetCurrentUser(c)
	if user != nil && user.UserID > 0 {
		req.CreatedBy = user.UserID
	}

	node, err := service.CreateProductNode(&req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, node)
}

// UpdateProductNode 更新产品节点
func UpdateProductNode(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		utils.BadRequest(c, "无效的ID")
		return
	}

	var req service.UpdateProductNodeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	node, err := service.UpdateProductNode(uint(id), &req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, node)
}

// DeleteProductNode 删除产品节点
func DeleteProductNode(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		utils.BadRequest(c, "无效的ID")
		return
	}

	if err := service.DeleteProductNode(uint(id)); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{"message": "删除成功"})
}
