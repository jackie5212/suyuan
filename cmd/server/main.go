package main

import (
	"fmt"
	"log"
	"suyuan/internal/config"
	"suyuan/internal/database"
	"suyuan/internal/handler"
	"suyuan/internal/middleware"
	"suyuan/internal/model"
	"suyuan/internal/service"

	"github.com/gin-gonic/gin"
)

func main() {
	// 初始化配置
	config.Init()

	// 初始化数据库
	database.Init()

	// 自动迁移数据表
	autoMigrate()

	// 初始化默认管理员账户
	initAdminUsers()

	// 初始化默认系统配置
	service.InitDefaultSystemConfigs()

	// 初始化默认节点类型
	service.InitDefaultNodeTypes()

	// 设置Gin模式
	gin.SetMode(config.GlobalConfig.Server.Mode)

	// 创建路由
	router := gin.New()
	router.Use(middleware.Logger())
	router.Use(gin.Recovery())
	
	// 配置CORS
	router.Use(func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Content-Length, Accept-Encoding, X-CSRF-Token, Authorization, accept, origin, Cache-Control, X-Requested-With")
		c.Writer.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS, GET, PUT, DELETE")
		
		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}
		
		c.Next()
	})

	// 静态文件服务
	router.Static("/uploads", "./uploads")
	router.StaticFile("/test-cors", "./static/test-cors.html")
	router.StaticFile("/login", "./static/login.html")
	router.StaticFile("/dashboard", "./static/dashboard.html")
	router.StaticFile("/enterprise/register", "./static/enterprise-register.html")
	router.StaticFile("/category/manage", "./static/category-manage.html")
	router.StaticFile("/product/list", "./static/product-list.html")
	router.StaticFile("/product/create", "./static/product-create.html")
	router.StaticFile("/product/edit", "./static/product-create.html")
	router.StaticFile("/batch/manage", "./static/batch-manage.html")
	router.StaticFile("/trace/manage", "./static/trace-manage.html")
	router.StaticFile("/quality/manage", "./static/quality-manage.html")
	router.StaticFile("/scan/stats", "./static/scan-stats.html")
	router.StaticFile("/system/settings", "./static/system-settings.html")
	router.StaticFile("/node-types/manage", "./static/node-types-manage.html")
	router.StaticFile("/product/nodes", "./static/product-nodes.html")
	router.StaticFile("/", "./static/login.html")

	// API路由组
	api := router.Group("/api/v1")
	{
		// 认证接口(无需Token)
		auth := api.Group("/auth")
		{
			auth.POST("/login", handler.Login)
			auth.POST("/register", handler.Register)
		}

		// 需要认证的接口
		protected := api.Group("")
		protected.Use(middleware.Auth())
		{
			// 用户信息
			protected.GET("/auth/profile", handler.GetProfile)

			// 企业接口
			enterprise := protected.Group("/enterprise")
			{
				enterprise.POST("/register", handler.RegisterEnterprise)
				enterprise.GET("/info", handler.GetEnterpriseInfo)
				enterprise.PUT("/update", handler.UpdateEnterprise)
				enterprise.POST("/approve", handler.ApproveEnterprise)      // 管理员审核通过
				enterprise.POST("/reject", handler.RejectEnterprise)        // 管理员拒绝
			}

			// 产品接口
			products := protected.Group("/products")
			{
				products.POST("", handler.CreateProduct)
				products.GET("", handler.GetProductList)
				products.GET("/:id", handler.GetProductDetail)
				products.PUT("/:id", handler.UpdateProduct)
				products.DELETE("/:id", handler.DeleteProduct)
			}

			// 分类接口
			categories := protected.Group("/categories")
			{
				categories.GET("", handler.GetCategories)
				categories.POST("", handler.CreateCategory)
				categories.PUT("/:id", handler.UpdateCategory)
				categories.DELETE("/:id", handler.DeleteCategory)
			}

			// 批次接口
			batches := protected.Group("/batches")
			{
				batches.POST("", handler.CreateBatch)
				batches.GET("", handler.GetBatchList)
				batches.GET("/:batch_no", handler.GetBatchDetail)
				batches.PUT("/:batch_no", handler.UpdateBatch)
				batches.DELETE("/:batch_no", handler.DeleteBatch)
			}

			// 溯源节点接口
			traces := protected.Group("/traces")
			{
				traces.POST("", handler.CreateTraceNode)
				traces.GET("/batch/:batch_no", handler.GetTraceNodes)
				traces.PUT("/:id", handler.UpdateTraceNode)
				traces.DELETE("/:id", handler.DeleteTraceNode)
			}

			// 质量检测接口
			quality := protected.Group("/quality")
			{
				quality.POST("/reports", handler.UploadQualityReport)
				quality.GET("/reports/batch/:batch_no", handler.GetQualityReports)
			}

			// 扫码接口
			scan := protected.Group("/scan")
			{
				scan.POST("/record", handler.RecordScan)
				scan.GET("/stats/:batch_no", handler.GetScanStats)
			}

			// 系统配置接口
			configs := protected.Group("/configs")
			{
				configs.GET("", handler.GetSystemConfigs)
				configs.PUT("", handler.UpdateSystemConfig)
			}

			// 节点类型管理接口
			nodeTypes := protected.Group("/node-types")
			{
				nodeTypes.GET("", handler.GetNodeTypes)
				nodeTypes.POST("", handler.CreateNodeType)
				nodeTypes.PUT("/:id", handler.UpdateNodeType)
				nodeTypes.DELETE("/:id", handler.DeleteNodeType)
			}

			// 产品节点接口
			productNodes := protected.Group("/product-nodes")
			{
				productNodes.GET("/product/:product_id", handler.GetProductNodes)
				productNodes.POST("", handler.CreateProductNode)
				productNodes.PUT("/:id", handler.UpdateProductNode)
				productNodes.DELETE("/:id", handler.DeleteProductNode)
			}
		}
	}

	// 启动服务器
	port := config.GlobalConfig.Server.Port
	log.Printf("服务器启动在端口 %d", port)
	if err := router.Run(fmt.Sprintf(":%d", port)); err != nil {
		log.Fatalf("服务器启动失败: %v", err)
	}
}

func autoMigrate() {
	database.DB.AutoMigrate(
		&model.User{},
		&model.Enterprise{},
		&model.Category{},
		&model.Product{},
		&model.ProductBatch{},
		&model.TraceNode{},
		&model.QualityReport{},
		&model.ScanLog{},
		&model.SystemConfig{}, // 添加系统配置表
		&model.NodeType{},      // 节点类型
		&model.ProductNode{},   // 产品节点
	)
	log.Println("数据库表迁移完成")
}

func initAdminUsers() {
	// 创建默认管理员账户
	admins := []struct {
		Username string
		Password string
		Nickname string
	}{
		{"admin", "admin123", "系统管理员"},
		{"superadmin", "super@2026", "超级管理员"},
	}

	for _, admin := range admins {
		if err := service.CreateAdminUser(admin.Username, admin.Password, admin.Nickname); err != nil {
			log.Printf("创建管理员账户失败 [%s]: %v", admin.Username, err)
		} else {
			log.Printf("管理员账户已就绪 [%s]", admin.Username)
		}
	}
}
