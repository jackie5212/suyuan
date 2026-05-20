package service

import (
	"fmt"
	"os"
	"path/filepath"
	"suyuan/internal/config"
	"time"

	qrcode "github.com/skip2/go-qrcode"
)

func GenerateQRCode(data string, batchNo string) (string, error) {
	uploadPath := config.GlobalConfig.Upload.Path

	if err := os.MkdirAll(uploadPath, os.ModePerm); err != nil {
		return "", fmt.Errorf("创建目录失败: %v", err)
	}

	filename := fmt.Sprintf("qr_%s_%d.png", batchNo, time.Now().Unix())
	filepath := filepath.Join(uploadPath, filename)

	err := qrcode.WriteFile(data, qrcode.Medium, 256, filepath)
	if err != nil {
		return "", fmt.Errorf("生成二维码失败: %v", err)
	}

	return filepath, nil
}
