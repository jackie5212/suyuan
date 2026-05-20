package service

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"net/http"
	"suyuan/internal/config"
	"suyuan/internal/database"
	"suyuan/internal/model"
	"suyuan/internal/utils"
)

type WeChatLoginRequest struct {
	Code string `json:"code"`
}

type WeChatSessionResponse struct {
	OpenID     string `json:"openid"`
	SessionKey string `json:"session_key"`
	UnionID    string `json:"unionid"`
	ErrCode    int    `json:"errcode"`
	ErrMsg     string `json:"errmsg"`
}

func WeChatLogin(code string) (*model.User, string, error) {
	appID := config.GlobalConfig.WeChat.AppID
	secret := config.GlobalConfig.WeChat.Secret

	url := fmt.Sprintf("https://api.weixin.qq.com/sns/jscode2session?appid=%s&secret=%s&js_code=%s&grant_type=authorization_code",
		appID, secret, code)

	resp, err := http.Get(url)
	if err != nil {
		return nil, "", fmt.Errorf("微信API请求失败: %v", err)
	}
	defer resp.Body.Close()

	body, err := ioutil.ReadAll(resp.Body)
	if err != nil {
		return nil, "", fmt.Errorf("读取响应失败: %v", err)
	}

	var sessionResp WeChatSessionResponse
	if err := json.Unmarshal(body, &sessionResp); err != nil {
		return nil, "", fmt.Errorf("解析响应失败: %v", err)
	}

	if sessionResp.ErrCode != 0 {
		return nil, "", fmt.Errorf("微信登录失败: %s", sessionResp.ErrMsg)
	}

	var user model.User
	result := database.DB.Where("openid = ?", sessionResp.OpenID).First(&user)

	if result.Error != nil {
		user = model.User{
			OpenID:   sessionResp.OpenID,
			UnionID:  sessionResp.UnionID,
			Nickname: "微信用户",
			Avatar:   "",
			Role:     model.RoleConsumer,
		}

		if err := database.DB.Create(&user).Error; err != nil {
			return nil, "", fmt.Errorf("创建用户失败: %v", err)
		}
	} else {
		if sessionResp.UnionID != "" && user.UnionID == "" {
			user.UnionID = sessionResp.UnionID
			database.DB.Save(&user)
		}
	}

	token, err := utils.GenerateToken(user.ID, user.OpenID, user.Role)
	if err != nil {
		return nil, "", fmt.Errorf("生成Token失败: %v", err)
	}

	return &user, token, nil
}

// TestLogin 测试登录（仅用于开发环境）
func TestLogin(username, password string) (*model.User, string, error) {
	// 简单的测试账户映射
	testAccounts := map[string]string{
		"admin":      "admin123",
		"user":       "user123",
		"superadmin": "super@2026",
	}

	expectedPassword, exists := testAccounts[username]
	if !exists || expectedPassword != password {
		return nil, "", fmt.Errorf("用户名或密码错误")
	}

	// 查找或创建测试用户
	openid := "admin_" + username
	if username == "user" {
		openid = "test_user"
	}

	var user model.User
	result := database.DB.Where("openid = ?", openid).First(&user)

	if result.Error != nil {
		// 如果用户不存在，创建新用户
		nickname := username
		role := model.RoleConsumer
		if username == "admin" || username == "superadmin" {
			nickname = username + "管理员"
			role = model.RoleEnterpriseAdmin
		}

		user = model.User{
			OpenID:   openid,
			Nickname: nickname,
			Role:     role,
		}
		if err := database.DB.Create(&user).Error; err != nil {
			return nil, "", fmt.Errorf("创建用户失败: %v", err)
		}
	}

	token, err := utils.GenerateToken(user.ID, user.OpenID, user.Role)
	if err != nil {
		return nil, "", fmt.Errorf("生成Token失败: %v", err)
	}

	return &user, token, nil
}

// CreateAdminUser 创建管理员账户（仅用于初始化）
func CreateAdminUser(username, password, nickname string) error {
	// 检查用户是否已存在
	var existingUser model.User
	result := database.DB.Where("openid = ?", "admin_"+username).First(&existingUser)
	if result.Error == nil {
		// 用户已存在，更新密码和角色
		existingUser.Nickname = nickname
		existingUser.Role = model.RoleEnterpriseAdmin
		return database.DB.Save(&existingUser).Error
	}

	// 创建新用户
	user := model.User{
		OpenID:   "admin_" + username,
		Nickname: nickname,
		Role:     model.RoleEnterpriseAdmin,
		Phone:    "",
	}

	return database.DB.Create(&user).Error
}

func GetUserProfile(userID uint) (*model.User, error) {
	var user model.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		return nil, fmt.Errorf("用户不存在")
	}
	return &user, nil
}
