package middleware

import (
	"strings"
	"suyuan/internal/utils"

	"github.com/gin-gonic/gin"
)

// UserClaims 用户声明结构
type UserClaims struct {
	UserID uint
	OpenID string
	Role   int
}

func Auth() gin.HandlerFunc {
	return func(c *gin.Context) {
		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			utils.Unauthorized(c, "未提供认证令牌")
			c.Abort()
			return
		}

		parts := strings.SplitN(authHeader, " ", 2)
		if len(parts) != 2 || parts[0] != "Bearer" {
			utils.Unauthorized(c, "认证令牌格式错误")
			c.Abort()
			return
		}

		claims, err := utils.ParseToken(parts[1])
		if err != nil {
			utils.Unauthorized(c, "认证令牌无效或已过期")
			c.Abort()
			return
		}

		c.Set("user_id", claims.UserID)
		c.Set("openid", claims.OpenID)
		c.Set("role", claims.Role)
		c.Next()
	}
}

// GetCurrentUser 从上下文中获取当前用户信息
func GetCurrentUser(c *gin.Context) *UserClaims {
	userID, exists := c.Get("user_id")
	if !exists {
		return nil
	}

	openID, _ := c.Get("openid")
	role, _ := c.Get("role")

	return &UserClaims{
		UserID: userID.(uint),
		OpenID: openID.(string),
		Role:   role.(int),
	}
}

func RequireRole(roles ...int) gin.HandlerFunc {
	return func(c *gin.Context) {
		userRole, exists := c.Get("role")
		if !exists {
			utils.Forbidden(c, "无权访问")
			c.Abort()
			return
		}

		role := userRole.(int)
		for _, r := range roles {
			if role == r {
				c.Next()
				return
			}
		}

		utils.Forbidden(c, "权限不足")
		c.Abort()
	}
}
