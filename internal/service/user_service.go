package service

import (
	"fmt"
	"suyuan/internal/database"
	"suyuan/internal/model"
	"suyuan/internal/utils"
)

// RegisterRequest 注册请求
type RegisterRequest struct {
	Username string `json:"username" binding:"required,min=3,max=20"`
	Password string `json:"password" binding:"required,min=6,max=20"`
	Nickname string `json:"nickname" binding:"required,max=50"`
	Phone    string `json:"phone" binding:"required,len=11"`
	Role     int    `json:"role"` // 1-企业管理员, 2-企业员工, 3-消费者
}

// Register 用户注册
func Register(req *RegisterRequest) (*model.User, error) {
	// 检查用户名是否已存在（使用 openid 存储用户名）
	var existingUser model.User
	result := database.DB.Where("openid = ?", "user_"+req.Username).First(&existingUser)
	if result.Error == nil {
		return nil, fmt.Errorf("用户名已存在")
	}

	// 密码加密
	hashedPassword, err := utils.HashPassword(req.Password)
	if err != nil {
		return nil, fmt.Errorf("密码加密失败: %v", err)
	}

	// 设置默认角色
	role := req.Role
	if role < 1 || role > 3 {
		role = model.RoleConsumer // 默认为消费者
	}

	// 创建用户
	user := model.User{
		OpenID:   "user_" + req.Username,
		Nickname: req.Nickname,
		Password: hashedPassword,
		Role:     role,
		Phone:    req.Phone,
	}

	if err := database.DB.Create(&user).Error; err != nil {
		return nil, fmt.Errorf("创建用户失败: %v", err)
	}

	return &user, nil
}

// LoginWithPassword 用户名密码登录
func LoginWithPassword(username, password string) (*model.User, string, error) {
	// 查找用户
	var user model.User
	result := database.DB.Where("openid = ?", "user_"+username).First(&user)
	if result.Error != nil {
		return nil, "", fmt.Errorf("用户名或密码错误")
	}

	// 验证密码
	if !utils.CheckPassword(password, user.Password) {
		return nil, "", fmt.Errorf("用户名或密码错误")
	}

	// 生成 token
	token, err := utils.GenerateToken(user.ID, user.OpenID, user.Role)
	if err != nil {
		return nil, "", fmt.Errorf("生成Token失败: %v", err)
	}

	return &user, token, nil
}
