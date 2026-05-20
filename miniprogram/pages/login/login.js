// pages/login/login.js
const app = getApp()

Page({
  data: {
    loading: false
  },

  onLoad() {
    // 检查是否已登录
    if (app.globalData.token) {
      // 根据角色跳转到不同首页
      const targetPage = app.globalData.currentApp === 'node' 
        ? '/pages/node/dashboard' 
        : '/pages/consumer/home'
      wx.switchTab({
        url: targetPage
      })
    }
  },

  handleLogin() {
    this.setData({ loading: true })

    wx.login({
      success: (res) => {
        if (res.code) {
          wx.request({
            url: `${app.globalData.apiBaseUrl}/auth/login`,
            method: 'POST',
            data: {
              code: res.code
            },
            success: (response) => {
              this.setData({ loading: false })
              
              if (response.data.code === 200) {
                const { token, user } = response.data.data
                
                app.globalData.token = token
                app.globalData.userInfo = user
                app.globalData.userRole = user.role
                
                // 根据角色切换端类型
                app.switchRole(user.role)
                
                wx.setStorageSync('token', token)
                wx.setStorageSync('userInfo', user)
                wx.setStorageSync('userRole', user.role)
                
                wx.showToast({
                  title: '登录成功',
                  icon: 'success'
                })
                
                setTimeout(() => {
                  // 根据角色跳转到不同首页
                  const targetPage = app.globalData.currentApp === 'node' 
                    ? '/pages/node/dashboard' 
                    : '/pages/consumer/home'
                  wx.switchTab({
                    url: targetPage
                  })
                }, 1500)
              } else {
                wx.showToast({
                  title: response.data.message || '登录失败',
                  icon: 'none'
                })
              }
            },
            fail: () => {
              this.setData({ loading: false })
              wx.showToast({
                title: '网络错误',
                icon: 'none'
              })
            }
          })
        }
      },
      fail: () => {
        this.setData({ loading: false })
        wx.showToast({
          title: '登录失败',
          icon: 'none'
        })
      }
    })
  }
})
