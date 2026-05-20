// pages/node/dashboard.js - 节点端工作台
const app = getApp()

Page({
  data: {
    userInfo: null,
    nodeInfo: null, // 节点信息
    stats: {
      todayScans: 0,
      totalBatches: 0,
      activeProducts: 0
    },
    recentBatches: [],
    loading: false
  },

  onShow() {
    this.setData({
      userInfo: app.globalData.userInfo
    })
    
    if (app.globalData.token) {
      this.loadStats()
      this.loadRecentBatches()
    }
  },

  // 加载统计数据
  loadStats() {
    this.setData({ loading: true })
    
    Promise.all([
      this.getBatchesCount(),
      this.getProductsCount()
    ]).then(() => {
      this.setData({ loading: false })
    }).catch((err) => {
      this.setData({ loading: false })
      console.error('加载统计失败:', err)
    })
  },

  // 获取批次数量
  getBatchesCount() {
    return app.request({
      url: '/batches',
      method: 'GET',
      data: { page: 1, page_size: 1 }
    }).then((data) => {
      this.setData({
        'stats.totalBatches': data.total || 0
      })
    })
  },

  // 获取产品数量
  getProductsCount() {
    return app.request({
      url: '/products',
      method: 'GET',
      data: { page: 1, page_size: 1 }
    }).then((data) => {
      this.setData({
        'stats.activeProducts': data.total || 0
      })
    })
  },

  // 加载最近批次
  loadRecentBatches() {
    app.request({
      url: '/batches',
      method: 'GET',
      data: { page: 1, page_size: 5 }
    }).then((data) => {
      this.setData({
        recentBatches: data.list || []
      })
    }).catch((err) => {
      console.error('加载批次失败:', err)
    })
  },

  // 快捷操作 - 创建批次
  goToCreateBatch() {
    wx.navigateTo({
      url: '/pages/admin/batch-manage?action=create'
    })
  },

  // 快捷操作 - 添加节点
  goToAddTrace() {
    wx.navigateTo({
      url: '/pages/admin/trace-manage'
    })
  },

  // 快捷操作 - 上传报告
  goToUploadReport() {
    wx.navigateTo({
      url: '/pages/admin/quality-manage'
    })
  },

  // 查看批次详情
  viewBatch(e) {
    const batchNo = e.currentTarget.dataset.batchno
    wx.navigateTo({
      url: `/pages/admin/batch-manage?batchNo=${batchNo}`
    })
  },

  // 下拉刷新
  onPullDownRefresh() {
    this.loadStats()
    this.loadRecentBatches()
    wx.stopPullDownRefresh()
  }
})
