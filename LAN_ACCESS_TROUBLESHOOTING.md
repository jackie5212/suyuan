# 局域网其他电脑无法访问 - 问题排查指南

## 🔍 问题现象
其他电脑在同一局域网内无法访问 `http://192.168.0.105:8080`，显示"网络错误"

---

## ✅ 已确认的配置（服务端）

```bash
# 1. 服务正在监听所有网络接口
$ sudo netstat -tlnp | grep 8080
tcp   0   0 0.0.0.0:8080   0.0.0.0:*   LISTEN   docker-proxy

# 2. Docker端口映射正确
$ sudo docker port suyuan-api
8080/tcp -> 0.0.0.0:8080
8080/tcp -> [::]:8080

# 3. 防火墙未启用
$ sudo ufw status
状态：不活动

# 4. 本机可以正常访问
$ curl http://192.168.0.105:8080/api/v1/auth/login
✅ 返回 200 OK
```

---

## 🛠️ 排查步骤

### 步骤1：在其他电脑上测试网络连通性

**在其他电脑的浏览器或命令行中执行：**

#### Windows 电脑：
```cmd
# 测试能否ping通服务器
ping 192.168.0.105

# 测试端口是否开放
telnet 192.168.0.105 8080
# 或使用 PowerShell
Test-NetConnection 192.168.0.105 -Port 8080
```

#### Mac/Linux 电脑：
```bash
# 测试ping
ping 192.168.0.105

# 测试端口
nc -zv 192.168.0.105 8080
# 或
curl http://192.168.0.105:8080/api/v1/auth/login
```

**预期结果：**
- ✅ ping 应该能通
- ✅ telnet/nc 应该显示端口开放
- ❌ 如果ping不通 → 网络层问题
- ❌ 如果ping通但端口不通 → 防火墙问题

---

### 步骤2：检查Ubuntu主机的防火墙设置

虽然ufw显示"不活动"，但可能有iptables规则阻止外部访问。

**在当前服务器上执行：**

```bash
# 查看完整的iptables规则
sudo iptables -L -n -v

# 特别关注INPUT链的规则
sudo iptables -L INPUT -n -v --line-numbers
```

**如果发现有DROP或REJECT规则，需要添加允许规则：**

```bash
# 允许8080端口的TCP连接
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT

# 保存规则（根据系统不同）
sudo iptables-save | sudo tee /etc/iptables/rules.v4
```

---

### 步骤3：检查Docker的网络模式

**查看Docker网络配置：**

```bash
# 查看docker-compose.yml中的网络配置
cat /home/suyuan/docker-compose.yml | grep -A 10 "networks"

# 查看API容器的网络详情
sudo docker inspect suyuan-api | grep -A 20 "NetworkSettings"
```

**确保端口绑定到 0.0.0.0：**

检查 `docker-compose.yml`：
```yaml
ports:
  - "8080:8080"  # ✅ 正确：绑定到所有接口
  # 而不是 "127.0.0.1:8080:8080"  ❌ 错误：只绑定本地
```

---

### 步骤4：检查路由器和网络隔离

**常见问题：**

1. **访客网络隔离**
   - 某些路由器会将设备隔离在访客网络
   - 确保所有设备连接到**同一个主WiFi网络**

2. **AP隔离**
   - 路由器可能启用了"AP隔离"或"客户端隔离"
   - 这会阻止设备间互相访问
   - 需要在路由器设置中关闭此功能

3. **VLAN隔离**
   - 如果使用了VLAN，确保所有设备在同一VLAN

**检查方法：**
- 登录路由器管理界面（通常是 192.168.0.1）
- 查找"无线设置" → "高级设置"
- 确保"AP隔离"、"客户端隔离"等选项**已关闭**

---

### 步骤5：检查Windows防火墙（如果其他电脑是Windows）

**在Windows电脑上：**

1. 打开"Windows Defender 防火墙"
2. 点击"高级设置"
3. 检查"入站规则"和"出站规则"
4. 确保没有阻止对 192.168.0.105:8080 的访问

**临时测试：**
- 暂时关闭Windows防火墙
- 再次尝试访问
- 如果可以访问，说明是防火墙问题

---

### 步骤6：使用网络诊断工具

**在其他电脑上运行：**

#### Windows PowerShell：
```powershell
# 详细的网络连接测试
Test-NetConnection 192.168.0.105 -Port 8080 -InformationLevel Detailed

# 跟踪路由路径
tracert 192.168.0.105
```

#### Mac/Linux：
```bash
# 详细的路由跟踪
traceroute 192.168.0.105

# 检查ARP表
arp -a | grep 192.168.0.105
```

---

## 🔧 快速修复方案

### 方案1：重启Docker和网络服务

```bash
# 在服务器上执行
cd /home/suyuan
sudo docker compose down
sudo systemctl restart docker
sudo docker compose up -d

# 等待10秒让服务启动
sleep 10

# 验证服务
sudo docker compose ps
curl http://192.168.0.105:8080/api/v1/auth/login -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'
```

### 方案2：明确指定绑定地址

修改 `/home/suyuan/docker-compose.yml`：

```yaml
services:
  api:
    ports:
      - "0.0.0.0:8080:8080"  # 明确绑定到所有接口
```

然后重启：
```bash
sudo docker compose down
sudo docker compose up -d
```

### 方案3：添加iptables规则

```bash
# 允许所有来源访问8080端口
sudo iptables -I INPUT -p tcp --dport 8080 -j ACCEPT

# 允许Docker网桥通信
sudo iptables -I FORWARD -i docker0 -o docker0 -j ACCEPT

# 保存规则
sudo apt-get install iptables-persistent
sudo netfilter-persistent save
```

---

## 📋 诊断清单

请在其他电脑上逐项检查：

- [ ] **网络连通性**：能ping通 192.168.0.105
- [ ] **端口可达性**：telnet 192.168.0.105 8080 能连接
- [ ] **同一网络**：所有设备连接到同一个WiFi/交换机
- [ ] **无网络隔离**：路由器未启用AP隔离或访客网络
- [ ] **防火墙放行**：Windows/Mac防火墙允许访问
- [ ] **IP地址正确**：确认服务器IP确实是 192.168.0.105

---

## 🧪 测试命令汇总

### 在服务器上（192.168.0.105）：
```bash
# 1. 确认IP地址
hostname -I

# 2. 确认服务运行
sudo docker compose ps

# 3. 确认端口监听
sudo netstat -tlnp | grep 8080

# 4. 本地测试
curl http://192.168.0.105:8080/api/v1/auth/login \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# 5. 查看实时日志（在其他电脑访问时观察）
sudo docker compose logs -f api
```

### 在其他电脑上：
```bash
# Windows CMD
ping 192.168.0.105
telnet 192.168.0.105 8080

# Windows PowerShell
Test-NetConnection 192.168.0.105 -Port 8080

# Mac/Linux
ping 192.168.0.105
nc -zv 192.168.0.105 8080
curl -v http://192.168.0.105:8080/api/v1/auth/login
```

---

## 💡 常见原因总结

| 原因 | 概率 | 解决方案 |
|------|------|----------|
| Windows防火墙阻止 | 40% | 关闭防火墙或添加入站规则 |
| 路由器AP隔离 | 25% | 关闭路由器的AP隔离功能 |
| 不在同一网络 | 15% | 确保连接到同一个WiFi |
| IP地址变化 | 10% | 重新获取IP并更新配置 |
| Docker网络配置 | 5% | 重启Docker服务 |
| iptables规则 | 5% | 添加允许规则 |

---

## 📞 下一步

如果以上步骤都无法解决，请提供以下信息：

1. **其他电脑的操作系统**（Windows/Mac/Linux）
2. **ping测试结果**
3. **telnet/nc测试结果**
4. **浏览器访问时的具体错误信息**
5. **服务器上的实时日志**：
   ```bash
   sudo docker compose logs -f api
   ```
   （在其他电脑尝试访问时运行此命令）
