# Docker部署完整操作日志

## 📋 目录

1. [环境准备](#1-环境准备)
2. [首次部署](#2-首次部署)
3. [日常运维](#3-日常运维)
4. [故障排查](#4-故障排查)
5. [常用命令速查](#5-常用命令速查)

---

## 1. 环境准备

### 1.1 服务器要求

```bash
# 检查系统信息
uname -a
cat /etc/os-release

# 检查硬件配置
nproc          # CPU核心数
free -h        # 内存
df -h /home    # 磁盘空间
```

**最低配置**:
- CPU: 2核
- 内存: 2GB
- 磁盘: 20GB

### 1.2 安装Docker环境

```bash
# 切换到项目目录
cd /home/suyuan

# 执行Docker安装脚本
sudo bash scripts/docker-setup.sh

# 重新登录使docker组权限生效
exit
ssh root@your-server
```

**验证安装**:
```bash
docker --version
docker compose version
docker run hello-world
```

### 1.3 上传项目代码

**方法1: Git克隆**
```bash
cd /home
git clone <your-repo-url> suyuan
cd suyuan
```

**方法2: SCP上传**
```bash
# 在本地执行
scp -r suyuan/ root@your-server:/home/
```

### 1.4 配置文件修改

```bash
cd /home/suyuan

# 编辑配置文件
vim configs/config.yaml
```

**必须修改的配置**:
```yaml
database:
  host: mysql              # ← Docker服务名
  password: YourStrongPassword  # ← 强密码
  
jwt:
  secret: random-string-here    # ← 随机字符串
  
wechat:
  appid: wx1234567890abcdef     # ← 你的AppID
  secret: your-secret-here      # ← 你的Secret
```

---

## 2. 首次部署

### 2.1 完整部署流程

```bash
cd /home/suyuan

# 赋予脚本执行权限
chmod +x deploy-full.sh deploy-quick.sh monitor.sh
chmod +x scripts/*.sh

# 执行完整部署
bash deploy-full.sh
```

**部署过程**:
```
步骤 1/7: 环境检查
  ✓ Docker已安装
  ✓ Docker Compose已安装
  ✓ 配置文件存在

步骤 2/7: 创建目录结构
  ✓ uploads/ logs/ backups/ 等目录创建完成

步骤 3/7: 停止旧服务
  ✓ 没有运行中的容器

步骤 4/7: 清理旧资源
  [询问] 是否清理旧的Docker镜像和容器? (y/n)

步骤 5/7: 构建Docker镜像
  [需要几分钟,请耐心等待]

步骤 6/7: 启动服务
  ✓ 服务启动成功

步骤 7/7: 健康检查
  ✓ API服务正常
  ✓ MySQL服务正常
```

### 2.2 快速部署(更新代码后)

```bash
cd /home/suyuan

# 拉取最新代码
git pull

# 快速重新部署
bash deploy-quick.sh
```

### 2.3 验证部署

```bash
# 查看容器状态
docker-compose -f docker-compose.prod.yml ps

# 应该看到:
# NAME             STATUS         PORTS
# suyuan-api       Up (healthy)   0.0.0.0:8080->8080/tcp
# suyuan-mysql     Up (healthy)   3306/tcp

# 测试API
curl http://localhost:8080/health

# 查看日志
docker-compose -f docker-compose.prod.yml logs -f api
```

---

## 3. 日常运维

### 3.1 使用监控脚本

```bash
cd /home/suyuan

# 运行交互式监控菜单
./monitor.sh
```

**功能菜单**:
```
1. 查看服务状态
2. 查看实时日志
3. 重启服务
4. 停止服务
5. 启动服务
6. 查看资源使用
7. 数据库备份
8. 清理无用镜像
9. 健康检查
0. 退出
```

### 3.2 数据库备份

**手动备份**:
```bash
cd /home/suyuan

# 执行备份(默认保留7天)
bash scripts/backup.sh

# 自定义保留天数(例如30天)
bash scripts/backup.sh 30
```

**自动备份(Crontab)**:
```bash
# 编辑crontab
crontab -e

# 添加每天凌晨2点备份
0 2 * * * cd /home/suyuan && bash scripts/backup.sh 7 >> /home/suyuan/logs/backup.log 2>&1

# 查看定时任务
crontab -l
```

**查看备份文件**:
```bash
ls -lh /home/suyuan/backups/

# 示例输出:
# -rw-r--r-- 1 root root 1.2M May 19 02:00 suyuan_backup_20260519_020000.sql.gz
# -rw-r--r-- 1 root root 1.1M May 18 02:00 suyuan_backup_20260518_020000.sql.gz
```

### 3.3 数据库恢复

```bash
cd /home/suyuan

# 查看可用备份
ls -lh backups/

# 恢复指定备份
bash scripts/restore.sh backups/suyuan_backup_20260519_020000.sql.gz

# 确认恢复(输入yes)
```

⚠️ **警告**: 恢复操作会覆盖当前数据库!

### 3.4 健康检查

```bash
cd /home/suyuan

# 执行全面健康检查
bash scripts/health-check.sh
```

**检查项目**:
- ✓ Docker服务状态
- ✓ 容器运行状态
- ✓ API服务响应
- ✓ MySQL连接
- ✓ 磁盘空间
- ✓ 内存使用
- ✓ 备份状态
- ✓ 日志文件

### 3.5 日志管理

**查看实时日志**:
```bash
# 所有服务
docker-compose -f docker-compose.prod.yml logs -f

# 仅API服务
docker-compose -f docker-compose.prod.yml logs -f api

# 仅MySQL服务
docker-compose -f docker-compose.prod.yml logs -f mysql

# 最近100行
docker-compose -f docker-compose.prod.yml logs --tail=100
```

**清理日志**:
```bash
# 清理30天前的日志
find /home/suyuan/logs -name "*.log" -mtime +30 -delete

# 清空当前日志文件
> /home/suyuan/logs/api.log
```

### 3.6 资源监控

```bash
# 实时资源使用
docker stats

# 一次性查看
docker stats --no-stream

# 查看磁盘使用
docker system df

# 查看项目目录大小
du -sh /home/suyuan/*
```

---

## 4. 故障排查

### 4.1 容器无法启动

```bash
# 查看详细错误
docker-compose -f docker-compose.prod.yml logs api

# 检查配置文件
cat configs/config.yaml

# 检查端口占用
sudo netstat -tlnp | grep 8080

# 重新启动
docker-compose -f docker-compose.prod.yml restart api
```

### 4.2 数据库连接失败

```bash
# 检查MySQL容器状态
docker ps | grep mysql

# 测试MySQL连接
docker exec suyuan-mysql mysqladmin ping -h localhost

# 查看MySQL日志
docker-compose -f docker-compose.prod.yml logs mysql

# 重启MySQL
docker-compose -f docker-compose.prod.yml restart mysql
```

### 4.3 API服务异常

```bash
# 查看API日志
docker-compose -f docker-compose.prod.yml logs -f api

# 进入容器调试
docker exec -it suyuan-api sh

# 检查容器内配置
cat /root/configs/config.yaml

# 重启API
docker-compose -f docker-compose.prod.yml restart api
```

### 4.4 磁盘空间不足

```bash
# 检查磁盘使用
df -h

# 清理Docker无用数据
docker system prune -af

# 清理旧备份
find /home/suyuan/backups -name "*.sql.gz" -mtime +7 -delete

# 清理旧日志
find /home/suyuan/logs -name "*.log" -mtime +30 -delete
```

### 4.5 内存不足

```bash
# 查看资源使用
docker stats

# 调整资源限制
vim docker-compose.prod.yml

# 修改deploy.resources.limits.memory
# 然后重新部署
bash deploy-quick.sh
```

### 4.6 网络问题

```bash
# 检查Docker网络
docker network ls
docker network inspect suyuan_suyuan-network

# 重启网络
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml up -d
```

---

## 5. 常用命令速查

### 5.1 Docker Compose命令

```bash
# 启动所有服务
docker-compose -f docker-compose.prod.yml up -d

# 停止所有服务
docker-compose -f docker-compose.prod.yml down

# 重启所有服务
docker-compose -f docker-compose.prod.yml restart

# 重启单个服务
docker-compose -f docker-compose.prod.yml restart api
docker-compose -f docker-compose.prod.yml restart mysql

# 查看服务状态
docker-compose -f docker-compose.prod.yml ps

# 查看日志
docker-compose -f docker-compose.prod.yml logs -f
docker-compose -f docker-compose.prod.yml logs -f api

# 构建镜像
docker-compose -f docker-compose.prod.yml build

# 扩展服务(多实例)
docker-compose -f docker-compose.prod.yml up -d --scale api=3
```

### 5.2 Docker命令

```bash
# 查看所有容器
docker ps -a

# 查看运行中的容器
docker ps

# 停止容器
docker stop suyuan-api

# 启动容器
docker start suyuan-api

# 删除容器
docker rm -f suyuan-api

# 进入容器
docker exec -it suyuan-api sh
docker exec -it suyuan-mysql mysql -u root -p

# 查看容器详情
docker inspect suyuan-api

# 查看容器日志
docker logs suyuan-api
docker logs -f suyuan-api
docker logs --tail=100 suyuan-api

# 查看资源使用
docker stats
docker stats --no-stream

# 清理
docker system prune -af
docker volume prune -f
docker network prune -f
```

### 5.3 数据库操作

```bash
# 进入MySQL命令行
docker exec -it suyuan-mysql mysql -u root -pSuyuan@2026

# 备份数据库
docker exec suyuan-mysql mysqldump -u root -pSuyuan@2026 suyuan > backup.sql

# 恢复数据库
docker exec -i suyuan-mysql mysql -u root -pSuyuan@2026 suyuan < backup.sql

# 查看数据库大小
docker exec suyuan-mysql mysql -u root -pSuyuan@2026 -e \
  "SELECT table_schema AS 'Database', 
   ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)' 
   FROM information_schema.tables 
   GROUP BY table_schema;"

# 查看表记录数
docker exec suyuan-mysql mysql -u root -pSuyuan@2026 suyuan -e \
  "SELECT table_name, table_rows FROM information_schema.tables 
   WHERE table_schema = 'suyuan';"
```

### 5.4 系统维护

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y  # Ubuntu
sudo yum update -y                       # CentOS

# 清理系统
sudo apt autoremove -y                   # Ubuntu
sudo yum autoremove -y                   # CentOS

# 查看系统负载
top
htop

# 查看磁盘IO
iostat -x 1

# 查看网络连接
netstat -tlnp
ss -tlnp
```

### 5.5 快捷别名(可选)

添加到 `~/.bashrc`:

```bash
# Docker快捷命令
alias dc='docker-compose -f /home/suyuan/docker-compose.prod.yml'
alias dlogs='docker-compose -f /home/suyuan/docker-compose.prod.yml logs -f'
alias dps='docker-compose -f /home/suyuan/docker-compose.prod.yml ps'
alias drestart='docker-compose -f /home/suyuan/docker-compose.prod.yml restart'

# 项目快捷命令
alias suyuan-deploy='cd /home/suyuan && bash deploy-full.sh'
alias suyuan-backup='cd /home/suyuan && bash scripts/backup.sh'
alias suyuan-health='cd /home/suyuan && bash scripts/health-check.sh'
alias suyuan-monitor='cd /home/suyuan && ./monitor.sh'

# 生效
source ~/.bashrc
```

使用:
```bash
dc up -d        # 启动服务
dlogs           # 查看日志
dps             # 查看状态
suyuan-health   # 健康检查
```

---

## 📝 部署检查清单

首次部署前请确认:

- [ ] 服务器配置满足要求(2核CPU, 2GB内存, 20GB磁盘)
- [ ] Docker已安装并正常运行
- [ ] 项目代码已上传到 `/home/suyuan`
- [ ] `configs/config.yaml` 已正确配置
  - [ ] database.host = mysql
  - [ ] database.password 已修改为强密码
  - [ ] jwt.secret 已修改为随机字符串
  - [ ] wechat.appid 和 secret 已填写
- [ ] 防火墙已配置(开放8080端口)
- [ ] 已执行 `chmod +x *.sh scripts/*.sh`
- [ ] 已运行 `bash deploy-full.sh`
- [ ] 健康检查通过
- [ ] 已设置自动备份(crontab)

---

## 🆘 紧急联系

如遇问题:
1. 查看日志: `docker-compose logs -f`
2. 健康检查: `bash scripts/health-check.sh`
3. 查看文档: `README.md`, `DOCKER_DEPLOY.md`
4. 重启服务: `docker-compose restart`

---

**最后更新**: 2026-05-19  
**版本**: v1.0
