// pages/scan/scan.js
const app = getApp()

Page({
  data: {
    scanResult: null,
    loading: false
  },

  onShow() {
    // 每次显示页面时自动扫码
    this.startScan()
  },

  startScan() {
    wx.scanCode({
      onlyFromCamera: true,
      scanType: ['qrCode'],
      success: (res) => {
        this.handleScanResult(res.result)
      },
      fail: (err) => {
        console.error('扫码失败:', err)
        if (err.errMsg.indexOf('cancel') === -1) {
          wx.showToast({
            title: '扫码失败',
            icon: 'none'
          })
        }
      }
    })
  },

  handleScanResult(result) {
    this.setData({ loading: true })

    // 从二维码中提取批次号
    let batchNo = ''
    if (result.indexOf('/trace/') !== -1) {
      batchNo = result.split('/trace/')[1]
    } else {
      batchNo = result
    }

    // 查询溯源信息
    app.request({
      url: `/batches/${batchNo}`,
      method: 'GET'
    }).then((data) => {
      this.setData({ 
        loading: false,
        scanResult: data
      })

      // 记录扫码
      this.recordScan(batchNo)

      // 跳转到溯源详情页
      wx.navigateTo({
        url: `/pages/trace/trace?batchNo=${batchNo}`
      })
    }).catch((err) => {
      this.setData({ loading: false })
      wx.showToast({
        title: '未找到溯源信息',
        icon: 'none'
      })
    })
  },

  recordScan(batchNo) {
    wx.getLocation({
      type: 'gcj02',
      success: (res) => {
        app.request({
          url: '/scan/record',
          method: 'POST',
          data: {
            batch_no: batchNo,
            location: `${res.latitude},${res.longitude}`,
            latitude: res.latitude,
            longitude: res.longitude,
            device_info: wx.getSystemInfoSync().model
          },
          needAuth: true
        }).catch((err) => {
          console.error('记录扫码失败:', err)
        })
      },
      fail: () => {
        // 即使获取位置失败也记录扫码
        app.request({
          url: '/scan/record',
          method: 'POST',
          data: {
            batch_no: batchNo,
            device_info: wx.getSystemInfoSync().model
          },
          needAuth: true
        }).catch((err) => {
          console.error('记录扫码失败:', err)
        })
      }
    })
  },

  manualInput() {
    wx.showModal({
      title: '手动输入批次号',
      editable: true,
      placeholderText: '请输入批次号',
      success: (res) => {
        if (res.confirm && res.content) {
          this.handleScanResult(res.content)
        }
      }
    })
  }
})
