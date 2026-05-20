package handler

import (
	"strconv"
	"suyuan/internal/database"
	"suyuan/internal/model"
	"suyuan/internal/service"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

func CreateTraceNode(c *gin.Context) {
	var node model.TraceNode
	if err := c.ShouldBindJSON(&node); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := service.CreateTraceNode(&node); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, node)
}

func GetTraceNodes(c *gin.Context) {
	batchNo := c.Param("batch_no")

	var batch model.ProductBatch
	if err := database.DB.Where("batch_no = ?", batchNo).First(&batch).Error; err != nil {
		utils.NotFound(c, "批次不存在")
		return
	}

	nodes, err := service.GetTraceNodesByBatch(batch.ID)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nodes)
}

func UpdateTraceNode(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)

	var node model.TraceNode
	if err := database.DB.First(&node, id).Error; err != nil {
		utils.NotFound(c, "节点不存在")
		return
	}

	if err := c.ShouldBindJSON(&node); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := service.UpdateTraceNode(&node); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, node)
}

func DeleteTraceNode(c *gin.Context) {
	id, _ := strconv.ParseUint(c.Param("id"), 10, 32)

	if err := service.DeleteTraceNode(uint(id)); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nil)
}

func UploadQualityReport(c *gin.Context) {
	var report model.QualityReport
	if err := c.ShouldBindJSON(&report); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	if err := service.CreateQualityReport(&report); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, report)
}

func GetQualityReports(c *gin.Context) {
	batchNo := c.Param("batch_no")

	var batch model.ProductBatch
	if err := database.DB.Where("batch_no = ?", batchNo).First(&batch).Error; err != nil {
		utils.NotFound(c, "批次不存在")
		return
	}

	reports, err := service.GetQualityReportsByBatch(batch.ID)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, reports)
}

func RecordScan(c *gin.Context) {
	var scanLog model.ScanLog
	if err := c.ShouldBindJSON(&scanLog); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	userID, exists := c.Get("user_id")
	if exists {
		uid := userID.(uint)
		scanLog.UserID = &uid
	}

	if err := service.RecordScan(&scanLog); err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, nil)
}

func GetScanStats(c *gin.Context) {
	batchNo := c.Param("batch_no")

	var batch model.ProductBatch
	if err := database.DB.Where("batch_no = ?", batchNo).First(&batch).Error; err != nil {
		utils.NotFound(c, "批次不存在")
		return
	}

	stats, err := service.GetScanStats(batch.ID)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, stats)
}
