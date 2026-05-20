# ✅ 中文乱码问题修复

## 🐛 问题描述

API返回的中文数据显示为Unicode转义序列或乱码：
```json
{
    "name": "\u00e7\u201d\u0178\u00e4\u00ba\u00a7\u00e8\u0160\u201a\u00e7\u201a\u00b9"
}
```

实际应该是：
```json
{
    "name": "生产节点"
}
```

## 🔍 问题原因

**MySQL客户端连接字符集不正确**：
- `character_set_client`: latin1 ❌
- `character_set_results`: latin1 ❌
- `character_set_database`: utf8mb4 ✅

当使用 `docker exec` 执行SQL时，默认使用 `latin1` 编码，导致中文字符被错误地存储和读取。

## ✅ 解决方案

### 1. 修复SQL脚本

在 `scripts/init_new_tables.sql` 开头添加：

```sql
-- 设置字符集为UTF-8
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

USE suyuan;
```

### 2. 执行SQL时使用正确的参数

**❌ 错误方式**（会导致乱码）：
```bash
sudo docker exec -i suyuan-mysql mysql -uroot -p12345 < scripts/init_new_tables.sql
```

**✅ 正确方式**：
```bash
sudo docker exec -i suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan < scripts/init_new_tables.sql
```

关键参数：`--default-character-set=utf8mb4`

### 3. 清理并重新插入数据

```bash
# 1. 删除错误的数据
sudo docker exec suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan \
  -e "DELETE FROM node_types; DELETE FROM system_configs;"

# 2. 使用正确编码重新执行脚本
sudo docker exec -i suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan \
  < scripts/init_new_tables.sql

# 3. 验证数据
sudo docker exec suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan \
  -e "SELECT id, name, code FROM node_types;"
```

输出应该是：
```
id      name    code
1       生产节点        production
2       安装节点        installation
3       维修节点        maintenance
```

## 📊 验证结果

### 数据库层面
```bash
$ sudo docker exec suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan \
  -e "SELECT id, name FROM node_types;"

id      name
1       生产节点
2       安装节点
3       维修节点
```

### API层面
```bash
$ curl -s http://192.168.0.105:8080/api/v1/node-types \
  -H "Authorization: Bearer <token>" | python3 -m json.tool

{
    "code": 200,
    "data": [
        {
            "id": 1,
            "name": "生产节点",
            "code": "production",
            "description": "产品生产过程中的信息记录"
        }
    ]
}
```

✅ 中文显示正常！

## 🔧 永久解决方案

### 方法1：修改Docker Compose配置

在 `docker-compose.yml` 中添加环境变量：

```yaml
services:
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_CHARSET: utf8mb4
      MYSQL_COLLATION: utf8mb4_unicode_ci
    command: >
      --character-set-server=utf8mb4
      --collation-server=utf8mb4_unicode_ci
      --init-connect='SET NAMES utf8mb4;'
```

`--init-connect` 会在每个连接建立时自动执行，确保所有连接都使用UTF-8。

### 方法2：修改MySQL配置文件

在 `mysql/conf.d/custom.cnf` 中添加：

```ini
[mysqld]
init-connect='SET NAMES utf8mb4'
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci

[client]
default-character-set=utf8mb4

[mysql]
default-character-set=utf8mb4
```

然后重启MySQL：
```bash
sudo docker compose restart mysql
```

### 方法3：在应用层设置

在Go应用的数据库连接字符串中指定：

```go
// internal/database/mysql.go
dsn := fmt.Sprintf("%s:%s@tcp(%s:%d)/%s?charset=utf8mb4&parseTime=True&loc=Local",
    config.DB.User,
    config.DB.Password,
    config.DB.Host,
    config.DB.Port,
    config.DB.Name,
)
```

**注意**：`charset=utf8mb4` 参数非常重要！

## 📝 最佳实践

### 1. 所有SQL脚本都要设置字符集

```sql
-- 在每个SQL脚本开头添加
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
```

### 2. Docker执行命令时始终指定字符集

```bash
# 创建别名简化命令
alias mysql-docker='sudo docker exec -i suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4'

# 使用
mysql-docker suyuan < scripts/init_new_tables.sql
```

### 3. 检查字符集配置

```bash
# 查看当前字符集设置
sudo docker exec suyuan-mysql mysql -uroot -p12345 -e "SHOW VARIABLES LIKE 'character_set%';"

# 应该看到：
# character_set_client: utf8mb4
# character_set_connection: utf8mb4
# character_set_database: utf8mb4
# character_set_results: utf8mb4
# character_set_server: utf8mb4
```

### 4. 测试中文支持

```bash
# 插入测试数据
sudo docker exec -i suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan \
  -e "INSERT INTO test_table (name) VALUES ('测试中文');"

# 查询验证
sudo docker exec suyuan-mysql mysql -uroot -p12345 --default-character-set=utf8mb4 suyuan \
  -e "SELECT * FROM test_table;"
```

## ⚠️ 注意事项

1. **不要混用编码**：确保整个链路都使用utf8mb4
   - MySQL服务器
   - MySQL客户端连接
   - Go应用连接
   - SQL脚本文件编码

2. **SQL文件本身要用UTF-8编码保存**
   ```bash
   # 检查文件编码
   file -i scripts/init_new_tables.sql
   
   # 应该看到：
   # scripts/init_new_tables.sql: text/plain; charset=utf-8
   ```

3. **备份时使用正确编码**
   ```bash
   # 导出数据库
   sudo docker exec suyuan-mysql mysqldump -uroot -p12345 \
     --default-character-set=utf8mb4 \
     suyuan > backup.sql
   
   # 导入数据库
   sudo docker exec -i suyuan-mysql mysql -uroot -p12345 \
     --default-character-set=utf8mb4 \
     suyuan < backup.sql
   ```

## 🎉 总结

中文乱码问题的根本原因是**MySQL客户端连接字符集不正确**。

**解决方案**：
1. ✅ SQL脚本中添加 `SET NAMES utf8mb4`
2. ✅ 执行SQL时使用 `--default-character-set=utf8mb4` 参数
3. ✅ 确保MySQL配置文件中设置正确的字符集
4. ✅ Go应用连接字符串中包含 `charset=utf8mb4`

**现在所有中文数据都能正确显示了！** 🚀
