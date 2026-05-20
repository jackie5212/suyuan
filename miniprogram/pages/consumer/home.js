// pages/consumer/home.js
const app = getApp()

Page({
  data: {
    userInfo: null,
    products: [],
    categories: [],
    selectedCategory: null,
    searchKeyword: '',
    loading: false,
    showSearch: false
  },

  onShow() {
    this.setData({
      userInfo: app.globalData.userInfo
    })
    
    if (app.globalData.token) {
      this.loadCategories()
      this.loadProducts()
    }
  },

  // 加载分类列表
  loadCategories() {
    app.request({
      url: '/categories',
      method: 'GET'
    }).then((data) => {
      this.setData({
        categories: data || []
      })
    }).catch((err) => {
      console.error('加载分类失败:', err)
    })
  },

  // 加载产品列表
  loadProducts() {
    this.setData({ loading: true })
    
    const params = {
      page: 1,
      page_size: 20
    }
    
    if (this.data.selectedCategory) {
      params.category_id = this.data.selectedCategory
    }
    
    app.request({
      url: '/products',
      method: 'GET',
      data: params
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

  // 选择分类
  selectCategory(e) {
    const categoryId = e.currentTarget.dataset.id
    this.setData({
      selectedCategory: categoryId === this.data.selectedCategory ? null : categoryId
    })
    this.loadProducts()
  },

  // 显示/隐藏搜索框
  toggleSearch() {
    this.setData({
      showSearch: !this.data.showSearch
    })
  },

  // 搜索输入
  onSearchInput(e) {
    this.setData({
      searchKeyword: e.detail.value
    })
  },

  // 执行搜索
  doSearch() {
    if (!this.data.searchKeyword.trim()) {
      wx.showToast({
        title: '请输入搜索关键词',
        icon: 'none'
      })
      return
    }
    
    this.setData({ loading: true })
    
    app.request({
      url: '/products',
      method: 'GET',
      data: {
        page: 1,
        page_size: 20,
        keyword: this.data.searchKeyword
      }
    }).then((data) => {
      this.setData({
        loading: false,
        products: data.list || []
      })
    }).catch((err) => {
      this.setData({ loading: false })
      console.error('搜索失败:', err)
    })
  },

  // 跳转到扫码页面
  goToScan() {
    wx.switchTab({
      url: '/pages/consumer/scan'
    })
  },

  // 查看产品详情
  viewProduct(e) {
    const productId = e.currentTarget.dataset.id
    wx.navigateTo({
      url: `/pages/consumer/product-detail?id=${productId}`
    })
  },

  // 下拉刷新
  onPullDownRefresh() {
    this.loadCategories()
    this.loadProducts()
    wx.stopPullDownRefresh()
  }
})
