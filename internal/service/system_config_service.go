package service

import (
	"fmt"
	"log"
	"suyuan/internal/database"
	"suyuan/internal/model"
)

// GetSystemConfig 获取系统配置
func GetSystemConfig(key string) (string, error) {
	var config model.SystemConfig
	if err := database.DB.Where("config_key = ?", key).First(&config).Error; err != nil {
		// 如果配置不存在，返回默认值
		switch key {
		case model.ConfigKeyProjectName:
			return "产品溯源系统", nil
		case model.ConfigKeyCopyright:
			return "© 2026 产品溯源系统", nil
		default:
			return "", nil
		}
	}
	return config.ConfigValue, nil
}

// GetAllSystemConfigs 获取所有系统配置
func GetAllSystemConfigs() (map[string]string, error) {
	var configs []model.SystemConfig
	if err := database.DB.Find(&configs).Error; err != nil {
		return nil, fmt.Errorf("查询系统配置失败: %v", err)
	}

	result := make(map[string]string)
	for _, config := range configs {
		result[config.ConfigKey] = config.ConfigValue
	}

	// 设置默认值
	if _, exists := result[model.ConfigKeyProjectName]; !exists {
		result[model.ConfigKeyProjectName] = "产品溯源系统"
	}
	if _, exists := result[model.ConfigKeyCopyright]; !exists {
		result[model.ConfigKeyCopyright] = "© 2026 产品溯源系统"
	}

	return result, nil
}

// UpdateSystemConfig 更新系统配置
func UpdateSystemConfig(key, value string) error {
	var config model.SystemConfig
	
	// 查找配置是否存在
	err := database.DB.Where("config_key = ?", key).First(&config).Error
	
	if err != nil {
		// 不存在则创建
		config = model.SystemConfig{
			ConfigKey:   key,
			ConfigValue: value,
			Description: get_configDescription(key),
		}
		if err := database.DB.Create(&config).Error; err != nil {
			return fmt.Errorf("创建配置失败: %v", err)
		}
	} else {
		// 存在则更新
		config.ConfigValue = value
		if err := database.DB.Save(&config).Error; err != nil {
			return fmt.Errorf("更新配置失败: %v", err)
		}
	}
	
	return nil
}

// InitDefaultSystemConfigs 初始化默认系统配置
func InitDefaultSystemConfigs() {
	// 先确保表存在
	if !database.DB.Migrator().HasTable(&model.SystemConfig{}) {
		log.Println("system_configs 表不存在，跳过初始化")
		return
	}
	
	defaults := map[string]string{
		model.ConfigKeyProjectName: "产品溯源系统",
		model.ConfigKeyCopyright:   "© 2026 产品溯源系统",
	}
	
	for key, value := range defaults {
		var count int64
		database.DB.Model(&model.SystemConfig{}).Where("config_key = ?", key).Count(&count)
		if count == 0 {
			database.DB.Create(&model.SystemConfig{
				ConfigKey:   key,
				ConfigValue: value,
				Description: get_configDescription(key),
			})
		}
	}
}

func get_configDescription(key string) string {
	switch key {
	case model.ConfigKeyProjectName:
		return "项目名称，将显示在所有页面标题中"
	case model.ConfigKeyCopyright:
		return "版权信息"
	default:
		return ""
	}
}
