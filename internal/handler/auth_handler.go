package handler

import (
	"suyuan/internal/service"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

type LoginRequest struct {
	Code     string `json:"code"`
	Username string `json:"username"`
	Password string `json:"password"`
}

func Login(c *gin.Context) {
	var req LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	// 如果提供了用户名和密码，使用测试登录或正式登录
	if req.Username != "" && req.Password != "" {
		// 先尝试正式登录（数据库中的用户）
		user, token, err := service.LoginWithPassword(req.Username, req.Password)
		if err == nil {
			// 登录成功
			utils.Success(c, gin.H{
				"user":  user,
				"token": token,
			})
			return
		}

		// 如果正式登录失败，尝试测试账户
		user, token, err = service.TestLogin(req.Username, req.Password)
		if err != nil {
			utils.ServerError(c, err.Error())
			return
		}
		utils.Success(c, gin.H{
			"user":  user,
			"token": token,
		})
		return
	}

	// 否则使用微信登录
	if req.Code == "" {
		utils.BadRequest(c, "缺少登录凭证")
		return
	}

	user, token, err := service.WeChatLogin(req.Code)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"user":  user,
		"token": token,
	})
}

// Register 用户注册
func Register(c *gin.Context) {
	var req service.RegisterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		utils.BadRequest(c, "参数错误")
		return
	}

	user, err := service.Register(&req)
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, gin.H{
		"user": user,
		"message": "注册成功，请登录",
	})
}

func GetProfile(c *gin.Context) {
	userID, _ := c.Get("user_id")

	user, err := service.GetUserProfile(userID.(uint))
	if err != nil {
		utils.ServerError(c, err.Error())
		return
	}

	utils.Success(c, user)
}
