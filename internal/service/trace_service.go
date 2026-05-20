package service

import (
	"fmt"
	"suyuan/internal/database"
	"suyuan/internal/model"
)

func CreateTraceNode(node *model.TraceNode) error {
	if err := database.DB.Create(node).Error; err != nil {
		return fmt.Errorf("创建溯源节点失败: %v", err)
	}
	return nil
}

func GetTraceNodesByBatch(batchID uint) ([]model.TraceNode, error) {
	var nodes []model.TraceNode
	if err := database.DB.Where("batch_id = ?", batchID).Order("created_at ASC").Find(&nodes).Error; err != nil {
		return nil, fmt.Errorf("查询溯源节点失败: %v", err)
	}
	return nodes, nil
}

func UpdateTraceNode(node *model.TraceNode) error {
	if err := database.DB.Save(node).Error; err != nil {
		return fmt.Errorf("更新溯源节点失败: %v", err)
	}
	return nil
}

func DeleteTraceNode(id uint) error {
	if err := database.DB.Delete(&model.TraceNode{}, id).Error; err != nil {
		return fmt.Errorf("删除溯源节点失败: %v", err)
	}
	return nil
}

func CreateQualityReport(report *model.QualityReport) error {
	if err := database.DB.Create(report).Error; err != nil {
		return fmt.Errorf("创建检测报告失败: %v", err)
	}
	return nil
}

func GetQualityReportsByBatch(batchID uint) ([]model.QualityReport, error) {
	var reports []model.QualityReport
	if err := database.DB.Where("batch_id = ?", batchID).Order("issued_date DESC").Find(&reports).Error; err != nil {
		return nil, fmt.Errorf("查询检测报告失败: %v", err)
	}
	return reports, nil
}

func RecordScan(scanLog *model.ScanLog) error {
	if err := database.DB.Create(scanLog).Error; err != nil {
		return fmt.Errorf("记录扫码失败: %v", err)
	}
	return nil
}

func GetScanStats(batchID uint) (map[string]interface{}, error) {
	var totalScans int64
	var todayScans int64

	database.DB.Model(&model.ScanLog{}).Where("batch_id = ?", batchID).Count(&totalScans)

	database.DB.Model(&model.ScanLog{}).
		Where("batch_id = ? AND DATE(scan_time) = CURDATE()", batchID).
		Count(&todayScans)

	stats := map[string]interface{}{
		"total_scans": totalScans,
		"today_scans": todayScans,
	}

	return stats, nil
}
