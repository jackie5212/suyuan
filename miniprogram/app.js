App({
  globalData: {
    userInfo: null,
    token: '',
    apiBaseUrl: 'http://192.168.0.105:8080/api/v1', // 局域网地址
    currentApp: 'consumer', // 'consumer' 或 'node'（节点端）
    userRole: null, // 1=超级管理员, 2=节点管理员, 3=消费者
    nodeType: null // 节点类型：production/processing/storage/logistics/sales
  },

  onLaunch() {
    // 检查登录状态
    const token = wx.getStorageSync('token')
    const userRole = wx.getStorageSync('userRole')
    if (token) {
      this.globalData.token = token
      this.globalData.userRole = userRole
      this.switchRole(userRole)
      this.checkLoginStatus()
    }
  },

  // 根据用户角色切换端类型
  switchRole(role) {
    if (role === 3) {
      // 消费者 - 用户端
      this.globalData.currentApp = 'consumer'
    } else {
      // 超级管理员/节点管理员 - 节点端
      this.globalData.currentApp = 'node'
    }
    // 保存当前端类型
    wx.setStorageSync('currentApp', this.globalData.currentApp)
  },

  checkLoginStatus() {
    wx.request({
      url: `${this.globalData.apiBaseUrl}/auth/profile`,
      method: 'GET',
      header: {
        'Authorization': `Bearer ${this.globalData.token}`
      },
      success: (res) => {
        if (res.data.code === 200) {
          this.globalData.userInfo = res.data.data
          // 更新用户角色
          const role = res.data.data.role
          this.globalData.userRole = role
          wx.setStorageSync('userRole', role)
          this.switchRole(role)
        } else {
          this.logout()
        }
      },
      fail: () => {
        this.logout()
      }
    })
  },

  logout() {
    this.globalData.token = ''
    this.globalData.userInfo = null
    this.globalData.userRole = null
    this.globalData.currentApp = 'consumer'
    wx.removeStorageSync('token')
    wx.removeStorageSync('userInfo')
    wx.removeStorageSync('userRole')
    wx.removeStorageSync('currentApp')
    wx.reLaunch({
      url: '/pages/login/login'
    })
  },

  request(options) {
    const { url, method = 'GET', data = {}, needAuth = true } = options
    
    const header = {
      'Content-Type': 'application/json'
    }

    if (needAuth && this.globalData.token) {
      header['Authorization'] = `Bearer ${this.globalData.token}`
    }

    return new Promise((resolve, reject) => {
      wx.request({
        url: `${this.globalData.apiBaseUrl}${url}`,
        method,
        data,
        header,
        success: (res) => {
          if (res.data.code === 200) {
            resolve(res.data.data)
          } else if (res.data.code === 401) {
            this.logout()
            reject(new Error('登录已过期'))
          } else {
            reject(new Error(res.data.message || '请求失败'))
          }
        },
        fail: (err) => {
          reject(err)
        }
      })
    })
  }
})
