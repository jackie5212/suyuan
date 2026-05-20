/**
 * 系统配置工具函数
 * 用于在所有页面中动态加载和应用系统配置
 */

// 获取项目名称
function getProjectName() {
    return localStorage.getItem('systemProjectName') || '产品溯源系统';
}

// 更新页面标题
function updatePageTitle(suffix = '') {
    const projectName = getProjectName();
    if (suffix) {
        document.title = `${projectName} - ${suffix}`;
    } else {
        document.title = projectName;
    }
}

// 初始化系统配置
async function initSystemConfig() {
    const token = localStorage.getItem('token');
    
    // 如果已经有缓存的配置，先应用
    const cachedName = localStorage.getItem('systemProjectName');
    if (cachedName) {
        updatePageTitle();
    }
    
    // 如果有token，尝试从服务器加载最新配置
    if (token) {
        try {
            const response = await fetch('/api/v1/configs', {
                headers: {
                    'Authorization': `Bearer ${token}`
                }
            });

            const data = await response.json();

            if (data.code === 200) {
                const configs = data.data || {};
                const projectName = configs.project_name || '产品溯源系统';
                
                // 保存到localStorage
                localStorage.setItem('systemProjectName', projectName);
                
                // 更新当前页面标题
                updatePageTitle();
            }
        } catch (error) {
            console.error('加载系统配置失败:', error);
        }
    }
}

// 在DOM加载完成后自动初始化
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initSystemConfig);
} else {
    initSystemConfig();
}
