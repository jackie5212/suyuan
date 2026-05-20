// pages/index/index.js
const app = getApp()

Page({
  data: {
    userInfo: null,
    products: [],
    loading: false
  },

  onShow() {
    this.setData({
      userInfo: app.globalData.userInfo
    })
    
    if (app.globalData.token) {
      this.loadProducts()
    }
  },

  loadProducts() {
    this.setData({ loading: true })
    
    app.request({
      url: '/products',
      method: 'GET',
      data: {
        page: 1,
        page_size: 10
      }
    }).then((data) => {
      this.setData({
        loading: false,
        products: data.list || []
      })
    }).catch((err) => {
      this.setData({ loading: false })
      console.error('加载产品失败:', err)
    })
  },

  goToScan() {
    wx.switchTab({
      url: '/pages/scan/scan'
    })
  },

  viewProduct(e) {
    const productId = e.currentTarget.dataset.id
    wx.navigateTo({
      url: `/pages/product/product?id=${productId}`
    })
  }
})
