package handler

import (
	"fmt"
	"strconv"
	"suyuan/internal/database"
	"suyuan/internal/model"
	"suyuan/internal/service"
	"suyuan/internal/utils"
	"time"

	"github.com/gin-gonic/gin"
)

func CreateBatch(c *gin.Context) {
	var batch model.ProductBatch
	if err := c.ShouldBindJSON(&batch); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if batch.BatchNo == "" {
		batch.BatchNo = fmt.Sprintf("BATCH%d", time.Now().Unix())
	}

	if err := database.DB.Create(&batch).Error; err != nil {
		utils.ServerError(c, "创建批次失败")
		return
	}

	qrData := fmt.Sprintf("https://suyuan.example.com/trace/%s", batch.BatchNo)
	qrPath, err := service.GenerateQRCode(qrData, batch.BatchNo)
	if err == nil {
		batch.QRCode = qrPath
		batch.QRData = qrData
		database.DB.Save(&batch)
	}

	utils.Success(c, batch)
}

func GetBatchList(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	productID := c.Query("product_id")

	var batches []model.ProductBatch
	var total int64

	query := database.DB.Model(&model.ProductBatch{}).Preload("Product")

	if productID != "" {
		query = query.Where("product_id = ?", productID)
	}

	query.Count(&total)

	offset := (page - 1) * pageSize
	if err := query.Offset(offset).Limit(pageSize).Order("created_at DESC").Find(&batches).Error; err != nil {
		utils.ServerError(c, "查询失败")
		return
	}

	utils.Success(c, gin.H{
		"list":      batches,
		"total":     total,
		"page":      page,
		"page_size": pageSize,
	})
}

func GetBatchDetail(c *gin.Context) {
	batchNo := c.Param("batch_no")

	var batch model.ProductBatch
	if err := database.DB.Preload("Product").Where("batch_no = ?", batchNo).First(&batch).Error; err != nil {
		utils.NotFound(c, "批次不存在")
		return
	}

	nodes, _ := service.GetTraceNodesByBatch(batch.ID)
	reports, _ := service.GetQualityReportsByBatch(batch.ID)

	utils.Success(c, gin.H{
		"batch":   batch,
		"nodes":   nodes,
		"reports": reports,
	})
}

func UpdateBatch(c *gin.Context) {
	batchNo := c.Param("batch_no")

	var batch model.ProductBatch
	if err := database.DB.Where("batch_no = ?", batchNo).First(&batch).Error; err != nil {
		utils.NotFound(c, "批次不存在")
		return
	}

	if err := c.ShouldBindJSON(&batch); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := database.DB.Save(&batch).Error; err != nil {
		utils.ServerError(c, "更新批次失败")
		return
	}

	utils.Success(c, batch)
}

func DeleteBatch(c *gin.Context) {
	batchNo := c.Param("batch_no")

	var batch model.ProductBatch
	if err := database.DB.Where("batch_no = ?", batchNo).First(&batch).Error; err != nil {
		utils.NotFound(c, "批次不存在")
		return
	}

	if err := database.DB.Delete(&batch).Error; err != nil {
		utils.ServerError(c, "删除批次失败")
		return
	}

	utils.Success(c, nil)
}
