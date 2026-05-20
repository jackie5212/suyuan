// pages/trace/trace.js
const app = getApp()

Page({
  data: {
    batchNo: '',
    batchInfo: null,
    nodes: [],
    reports: [],
    loading: true
  },

  onLoad(options) {
    const batchNo = options.batchNo
    if (batchNo) {
      this.setData({ batchNo })
      this.loadTraceInfo(batchNo)
    }
  },

  loadTraceInfo(batchNo) {
    this.setData({ loading: true })

    app.request({
      url: `/batches/${batchNo}`,
      method: 'GET'
    }).then((data) => {
      this.setData({
        loading: false,
        batchInfo: data.batch,
        nodes: data.nodes || [],
        reports: data.reports || []
      })
    }).catch((err) => {
      this.setData({ loading: false })
      wx.showToast({
        title: '加载失败',
        icon: 'none'
      })
    })
  },

  formatDate(dateStr) {
    if (!dateStr) return ''
    const date = new Date(dateStr)
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`
  },

  getNodeTypeText(type) {
    const typeMap = {
      'production': '生产环节',
      'processing': '加工环节',
      'storage': '仓储环节',
      'logistics': '物流环节',
      'sales': '销售环节'
    }
    return typeMap[type] || type
  },

  previewImage(e) {
    const images = e.currentTarget.dataset.images
    if (images && images.length > 0) {
      wx.previewImage({
        urls: images
      })
    }
  }
})
