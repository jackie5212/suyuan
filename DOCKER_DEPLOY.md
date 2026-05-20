# Docker生产环境部署指南

## 架构优势

您的设计思路非常正确!使用Docker隔离每个服务有以下优势:

### ✅ 优点

1. **故障隔离**: MySQL崩溃不会影响Go服务,反之亦然
2. **资源限制**: 可以为每个容器设置CPU和内存上限
3. **独立扩展**: 可以单独扩展API服务而不影响数据库
4. **易于维护**: 每个服务可以独立升级、重启
5. **环境一致**: 开发、测试、生产环境完全一致
6. **快速恢复**: 容器崩溃后自动重启
7. **简化部署**: 一键部署所有服务

### 📊 资源分配建议

```yaml
MySQL容器:
  - CPU: 0.5-1核
  - 内存: 256-512MB
  - 磁盘: 根据数据量(建议10GB+)

API容器:
  - CPU: 0.25-1核
  - 内存: 128-512MB
  
Nginx容器(可选):
  - CPU: 0.1-0.25核
  - 内存: 64-128MB
```

## 部署步骤

### 1. 服务器要求

**最低配置**:
- CPU: 2核
- 内存: 2GB
- 磁盘: 20GB
- 系统: Ubuntu 20.04+ / CentOS 7+

**推荐配置**:
- CPU: 4核
- 内存: 4GB
- 磁盘: 50GB SSD
- 系统: Ubuntu 22.04 LTS

### 2. 安装Docker

```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com | bash
sudo systemctl enable docker
sudo systemctl start docker

# 验证安装
docker --version
docker-compose --version
```

### 3. 上传项目

```bash
# 方法1: Git克隆
git clone <your-repo-url> /opt/suyuan
cd /opt/suyuan

# 方法2: SCP上传
scp -r suyuan/ root@your-server:/opt/
cd /opt/suyuan
```

### 4. 配置环境变量

编辑 `configs/config.yaml`:

```yaml
server:
  port: 8080
  mode: release  # 生产环境

database:
  host: mysql    # Docker服务名,不是localhost
  port: 3306
  user: root
  password: Suyuan@2026  # 强密码
  dbname: suyuan

jwt:
  secret: change-this-to-random-string-in-production
  expire: 7200

wechat:
  appid: wx1234567890abcdef
  secret: your-secret-here
```

**重要**: 
- `database.host` 必须是 `mysql` (Docker服务名)
- 修改JWT secret为随机字符串
- 填写正确的微信AppID和Secret

### 5. 执行部署脚本

```bash
# 赋予执行权限
chmod +x deploy.sh monitor.sh

# 执行部署
./deploy.sh
```

部署脚本会自动:
1. 检查Docker环境
2. 创建必要目录
3. 构建Docker镜像
4. 启动所有服务
5. 健康检查

### 6. 验证部署

```bash
# 查看服务状态
docker-compose -f docker-compose.prod.yml ps

# 应该看到:
# NAME             STATUS         PORTS
# suyuan-api       Up (healthy)   0.0.0.0:8080->8080/tcp
# suyuan-mysql     Up (healthy)   3306/tcp, 33060/tcp

# 测试API
curl http://localhost:8080/health

# 查看日志
docker-compose -f docker-compose.prod.yml logs -f api
```

### 7. 配置防火墙

```bash
# Ubuntu (UFW)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 8080/tcp
sudo ufw enable

# CentOS (firewalld)
sudo firewall-cmd --permanent --add-port=80/tcp
sudo firewall-cmd --permanent --add-port=443/tcp
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --reload
```

### 8. 配置域名(可选)

如果使用Nginx,需要:

1. 将域名解析到服务器IP
2. 申请SSL证书(Let's Encrypt免费)
3. 放置证书到 `nginx/ssl/` 目录
4. 修改 `nginx/conf.d/default.conf` 启用HTTPS
5. 重启Nginx: `docker-compose -f docker-compose.prod.yml restart nginx`

## 运维管理

### 使用监控脚本

```bash
./monitor.sh
```

提供以下功能:
1. 查看服务状态
2. 查看实时日志
3. 重启/停止/启动服务
4. 查看资源使用
5. 数据库备份(自动保留7天)
6. 清理无用镜像
7. 健康检查

### 常用命令

```bash
# 查看所有容器状态
docker-compose -f docker-compose.prod.yml ps

# 查看实时日志
docker-compose -f docker-compose.prod.yml logs -f

# 只看API日志
docker-compose -f docker-compose.prod.yml logs -f api

# 重启单个服务
docker-compose -f docker-compose.prod.yml restart api

# 停止所有服务
docker-compose -f docker-compose.prod.yml down

# 启动所有服务
docker-compose -f docker-compose.prod.yml up -d

# 进入MySQL容器
docker exec -it suyuan-mysql mysql -u root -p

# 进入API容器
docker exec -it suyuan-api sh

# 查看资源使用
docker stats

# 备份数据库
docker exec suyuan-mysql mysqldump -u root -pSuyuan@2026 suyuan > backup.sql

# 恢复数据库
docker exec -i suyuan-mysql mysql -u root -pSuyuan@2026 suyuan < backup.sql
```

### 日志管理

```bash
# 查看API日志
docker logs suyuan-api

# 查看最近100行
docker logs --tail 100 suyuan-api

# 实时跟踪日志
docker logs -f suyuan-api

# 日志文件位置
ls -lh logs/
```

### 数据备份

**自动备份**(在monitor.sh中):
```bash
./monitor.sh
# 选择选项 7: 数据库备份
```

**手动备份**:
```bash
# 备份数据库
docker exec suyuan-mysql mysqldump -u root -pSuyuan@2026 suyuan > backup_$(date +%Y%m%d).sql

# 备份上传文件
tar -czf uploads_backup_$(date +%Y%m%d).tar.gz uploads/

# 备份到远程服务器
scp backup_*.sql user@backup-server:/backups/
```

**定时备份**(crontab):
```bash
# 编辑crontab
crontab -e

# 每天凌晨2点备份
0 2 * * * /opt/suyuan/monitor.sh backup >> /var/log/suyuan-backup.log 2>&1
```

## 性能优化

### 1. MySQL优化

已配置在 `mysql/conf.d/custom.cnf`:
- InnoDB缓冲池: 256MB
- 最大连接数: 200
- 慢查询日志: 开启

根据服务器内存调整 `innodb_buffer_pool_size`:
- 2GB内存: 256M
- 4GB内存: 512M
- 8GB内存: 1G

### 2. API服务优化

在 `docker-compose.prod.yml` 中已配置资源限制:
```yaml
deploy:
  resources:
    limits:
      cpus: '1.0'
      memory: 512M
```

### 3. Nginx优化

- 启用gzip压缩
- 设置缓存头
- 连接超时优化

## 故障排查

### 问题1: 容器无法启动

```bash
# 查看详细日志
docker-compose -f docker-compose.prod.yml logs api

# 检查配置文件
cat configs/config.yaml

# 检查端口占用
sudo netstat -tlnp | grep 8080
```

### 问题2: 数据库连接失败

```bash
# 检查MySQL是否运行
docker-compose -f docker-compose.prod.yml ps mysql

# 测试连接
docker exec suyuan-mysql mysqladmin ping -h localhost

# 查看MySQL日志
docker-compose -f docker-compose.prod.yml logs mysql
```

### 问题3: 内存不足

```bash
# 查看资源使用
docker stats

# 清理无用镜像
docker system prune -af

# 调整资源限制
vim docker-compose.prod.yml
```

### 问题4: 磁盘空间不足

```bash
# 查看磁盘使用
df -h
docker system df

# 清理日志
docker-compose -f docker-compose.prod.yml logs --tail=50 > /dev/null

# 清理旧备份
find ./backups -name "*.sql" -mtime +30 -delete
```

## 安全建议

1. **修改默认密码**: 立即修改MySQL密码
2. **防火墙**: 只开放必要端口
3. **HTTPS**: 生产环境必须使用HTTPS
4. **定期更新**: 定期更新Docker镜像
5. **备份策略**: 每日备份,异地存储
6. **监控告警**: 设置资源监控和告警
7. **访问控制**: 限制数据库仅内网访问

## 监控告警(进阶)

可以使用以下工具:

1. **Prometheus + Grafana**: 完整监控方案
2. **Portainer**: Docker可视化管理
3. **Watchtower**: 自动更新镜像
4. **Logrotate**: 日志轮转

示例 - 安装Portainer:
```bash
docker volume create portainer_data
docker run -d \
  -p 9000:9000 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce
```

访问 `http://your-server:9000` 管理Docker。

## 总结

您的Docker化设计方案非常优秀:

✅ **服务隔离**: 每个服务独立运行  
✅ **资源控制**: 限制CPU和内存使用  
✅ **自动恢复**: 容器崩溃自动重启  
✅ **易于扩展**: 可单独扩展某个服务  
✅ **简化运维**: 统一的部署和管理  

这种设计可以确保即使某个服务出现问题,也不会导致整个服务器崩溃,大大提高了系统的稳定性和可靠性!
