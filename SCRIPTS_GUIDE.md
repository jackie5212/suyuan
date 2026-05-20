# 部署脚本使用指南

## 📁 脚本清单

### 核心部署脚本

| 脚本文件 | 用途 | 执行位置 | 说明 |
|---------|------|---------|------|
| `deploy-full.sh` | 完整部署 | `/home/suyuan/` | 首次部署或重大更新 |
| `deploy-quick.sh` | 快速部署 | `/home/suyuan/` | 日常代码更新 |
| `monitor.sh` | 运维管理 | `/home/suyuan/` | 交互式菜单,9项功能 |

### 辅助脚本 (scripts/)

| 脚本文件 | 用途 | 执行位置 | 说明 |
|---------|------|---------|------|
| `docker-setup.sh` | Docker安装 | 任意位置 | 首次安装Docker环境 |
| `backup.sh` | 数据库备份 | `/home/suyuan/` | 手动备份数据库 |
| `restore.sh` | 数据库恢复 | `/home/suyuan/` | 从备份恢复数据 |
| `health-check.sh` | 健康检查 | `/home/suyuan/` | 8项系统检查 |

---

## 🚀 快速开始

### 场景1: 全新服务器部署

```bash
# 1. SSH登录服务器
ssh root@your-server

# 2. 安装Docker
cd /home/suyuan
sudo bash scripts/docker-setup.sh

# 3. 重新登录使权限生效
exit
ssh root@your-server

# 4. 上传项目代码(或使用Git)
cd /home
git clone <your-repo-url> suyuan
cd suyuan

# 5. 修改配置
vim configs/config.yaml

# 6. 赋予执行权限
chmod +x deploy-full.sh deploy-quick.sh monitor.sh
chmod +x scripts/*.sh

# 7. 执行完整部署
bash deploy-full.sh

# 8. 验证部署
curl http://localhost:8080/health
```

### 场景2: 日常更新部署

```bash
cd /home/suyuan

# 拉取最新代码
git pull

# 快速重新部署
bash deploy-quick.sh

# 查看日志确认
docker-compose -f docker-compose.prod.yml logs -f api
```

### 场景3: 数据库备份

```bash
cd /home/suyuan

# 手动备份
bash scripts/backup.sh

# 设置自动备份(每天凌晨2点)
crontab -e
# 添加: 0 2 * * * cd /home/suyuan && bash scripts/backup.sh 7 >> /home/suyuan/logs/backup.log 2>&1
```

### 场景4: 系统健康检查

```bash
cd /home/suyuan

# 执行全面检查
bash scripts/health-check.sh

# 或使用监控菜单
./monitor.sh
# 选择选项 9: 健康检查
```

---

## 📖 详细使用说明

### 1. docker-setup.sh

**用途**: 在服务器上安装和配置Docker环境

**执行**:
```bash
sudo bash scripts/docker-setup.sh
```

**功能**:
- ✓ 检测操作系统
- ✓ 安装Docker Engine
- ✓ 安装Docker Compose
- ✓ 配置用户权限
- ✓ 配置镜像加速(可选)
- ✓ 启动并验证Docker服务

**注意事项**:
- 需要root权限
- 会自动检测Ubuntu/CentOS系统
- 可选择是否配置国内镜像加速

---

### 2. deploy-full.sh

**用途**: 完整的系统部署流程

**执行**:
```bash
cd /home/suyuan
bash deploy-full.sh
```

**步骤**:
1. 环境检查(Docker、配置文件)
2. 创建目录结构(uploads、logs、backups等)
3. 停止旧服务
4. 清理旧资源(可选)
5. 构建Docker镜像
6. 启动所有服务
7. 健康检查

**适用场景**:
- 首次部署
- 重大版本更新
- 更换服务器

**预计时间**: 5-10分钟(取决于网络速度)

---

### 3. deploy-quick.sh

**用途**: 快速重新部署

**执行**:
```bash
cd /home/suyuan
bash deploy-quick.sh
```

**步骤**:
1. 停止旧服务
2. 构建新镜像
3. 启动服务
4. 健康检查

**适用场景**:
- 代码更新
- 配置修改
- Bug修复

**预计时间**: 2-5分钟

---

### 4. monitor.sh

**用途**: 交互式运维管理菜单

**执行**:
```bash
cd /home/suyuan
./monitor.sh
```

**功能菜单**:
```
1. 查看服务状态          - 显示所有容器运行状态
2. 查看实时日志          - 跟踪指定服务的日志
3. 重启服务             - 重启所有容器
4. 停止服务             - 停止所有容器
5. 启动服务             - 启动所有容器
6. 查看资源使用         - CPU、内存、磁盘统计
7. 数据库备份           - 执行数据库备份
8. 清理无用镜像         - 清理Docker缓存
9. 健康检查             - 8项系统检查
0. 退出
```

**特点**:
- 交互式菜单,操作简单
- 适合日常运维
- 集成常用功能

---

### 5. backup.sh

**用途**: MySQL数据库备份

**执行**:
```bash
cd /home/suyuan

# 默认保留7天
bash scripts/backup.sh

# 自定义保留天数
bash scripts/backup.sh 30
```

**功能**:
- 压缩备份(.sql.gz)
- 自动清理旧备份
- 显示备份统计信息

**备份位置**: `/home/suyuan/backups/`

**文件格式**: `suyuan_backup_YYYYMMDD_HHMMSS.sql.gz`

**自动备份设置**:
```bash
crontab -e
# 每天凌晨2点备份,保留7天
0 2 * * * cd /home/suyuan && bash scripts/backup.sh 7 >> /home/suyuan/logs/backup.log 2>&1
```

---

### 6. restore.sh

**用途**: 从备份恢复数据库

**执行**:
```bash
cd /home/suyuan

# 查看可用备份
ls -lh backups/

# 恢复指定备份
bash scripts/restore.sh backups/suyuan_backup_20260519_020000.sql.gz
```

**警告**: ⚠️ 此操作会覆盖当前数据库!

**流程**:
1. 停止API服务
2. 解压并恢复数据库
3. 重启API服务

**安全措施**:
- 需要输入 "yes" 确认
- 自动停止API防止数据写入
- 恢复后自动重启服务

---

### 7. health-check.sh

**用途**: 全面的系统健康检查

**执行**:
```bash
cd /home/suyuan
bash scripts/health-check.sh
```

**检查项目**:
1. ✓ Docker服务状态
2. ✓ 容器运行状态(MySQL、API)
3. ✓ API服务响应(HTTP状态码)
4. ✓ MySQL数据库连接
5. ✓ 磁盘空间使用率
6. ✓ 内存使用率
7. ✓ 备份状态(最新备份时间)
8. ✓ 日志文件大小

**输出示例**:
```
[1/8] Docker服务检查
  ✓ Docker服务运行正常

[2/8] 容器状态检查
  ✓ suyuan-mysql: 健康
  ✓ suyuan-api: 健康

[3/8] API服务检查
  ✓ API响应正常 (HTTP 200)

...

✓ 所有检查通过! 系统运行正常
```

**返回码**:
- 0: 所有检查通过
- 1: 发现错误,需要处理

---

## 🔧 脚本参数说明

### backup.sh 参数

```bash
bash scripts/backup.sh [保留天数]

示例:
bash scripts/backup.sh        # 默认保留7天
bash scripts/backup.sh 7      # 保留7天
bash scripts/backup.sh 30     # 保留30天
bash scripts/backup.sh 90     # 保留90天
```

### restore.sh 参数

```bash
bash scripts/restore.sh <备份文件路径>

示例:
bash scripts/restore.sh backups/suyuan_backup_20260519_020000.sql.gz
```

---

## 💡 最佳实践

### 1. 定期备份策略

```bash
# 编辑crontab
crontab -e

# 每天凌晨2点备份,保留7天
0 2 * * * cd /home/suyuan && bash scripts/backup.sh 7 >> /home/suyuan/logs/backup.log 2>&1

# 每周日凌晨3点完整备份,保留30天
0 3 * * 0 cd /home/suyuan && bash scripts/backup.sh 30 >> /home/suyuan/logs/backup.log 2>&1
```

### 2. 定期健康检查

```bash
# 每小时检查一次
0 * * * * cd /home/suyuan && bash scripts/health-check.sh >> /home/suyuan/logs/health.log 2>&1
```

### 3. 日志轮转

```bash
# 每天清理30天前的日志
0 4 * * * find /home/suyuan/logs -name "*.log" -mtime +30 -delete
```

### 4. 磁盘监控

```bash
# 当磁盘使用超过85%时告警
0 */6 * * * df -h /home | awk 'NR==2 {if($5+0 > 85) print "磁盘警告: "$5}' | mail -s "磁盘告警" admin@example.com
```

---

## ⚠️ 注意事项

1. **执行权限**: 所有脚本需要先赋予执行权限
   ```bash
   chmod +x *.sh scripts/*.sh
   ```

2. **工作目录**: 大部分脚本需要在 `/home/suyuan` 目录下执行

3. **Docker权限**: 确保当前用户在docker组中
   ```bash
   groups  # 应该看到 docker
   ```

4. **配置文件**: 部署前务必检查 `configs/config.yaml`

5. **备份优先**: 进行重大操作前先备份数据库

6. **日志查看**: 遇到问题首先查看日志
   ```bash
   docker-compose logs -f
   ```

---

## 🆘 常见问题

### Q1: 脚本执行权限被拒绝?

```bash
chmod +x script-name.sh
bash script-name.sh  # 或使用 sh
```

### Q2: Docker命令需要sudo?

```bash
# 将用户加入docker组
sudo usermod -aG docker $USER

# 重新登录
exit
ssh user@server
```

### Q3: 备份文件在哪里?

```bash
ls -lh /home/suyuan/backups/
```

### Q4: 如何查看某个脚本的帮助?

```bash
head -20 script-name.sh  # 查看脚本头部注释
```

### Q5: 部署失败怎么办?

```bash
# 1. 查看错误日志
docker-compose logs -f

# 2. 检查配置
cat configs/config.yaml

# 3. 查看健康检查
bash scripts/health-check.sh

# 4. 重新部署
bash deploy-full.sh
```

---

## 📞 技术支持

如遇问题:
1. 查看 `DEPLOYMENT_LOG.md` 完整操作日志
2. 查看 `DOCKER_DEPLOY.md` Docker部署文档
3. 执行 `bash scripts/health-check.sh` 诊断问题
4. 查看容器日志: `docker-compose logs -f`

---

**最后更新**: 2026-05-19  
**版本**: v1.0
