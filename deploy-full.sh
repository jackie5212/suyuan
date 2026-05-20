#!/bin/bash

###############################################################################
# 产品溯源系统 - 完整部署脚本
# 用途: 一键部署整个系统到Docker环境
# 位置: /home/suyuan/deploy.sh
# 执行: bash deploy.sh
###############################################################################

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 日志函数
log_step() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# 项目目录
PROJECT_DIR="/home/suyuan"
COMPOSE_FILE="docker-compose.prod.yml"

echo ""
echo "=========================================="
echo "  产品溯源系统 - Docker部署"
echo "=========================================="
echo "  部署时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "  部署目录: $PROJECT_DIR"
echo "=========================================="
echo ""

# ========== 前置确认 ==========
echo -e "${YELLOW}部署前确认:${NC}"
echo ""

# 检查配置文件
log_info "检查配置文件..."
if [ ! -f "configs/config.yaml" ]; then
    log_error "configs/config.yaml 不存在"
    exit 1
fi

# 检查必要配置
if grep -q "your-appid" configs/config.yaml || grep -q "your-secret" configs/config.yaml; then
    log_warning "检测到默认配置,请确保已修改 configs/config.yaml"
    read -p "是否继续? (y/n): " CONTINUE_CONFIG
    if [ "$CONTINUE_CONFIG" != "y" ]; then
        log_info "请先修改配置文件后重新运行"
        exit 0
    fi
fi

# 询问是否清理旧资源
read -p "是否清理旧的Docker镜像和容器? (y/n): " CLEANUP

# 确认开始部署
echo ""
log_warning "即将开始部署,这将:"
echo "  1. 停止现有服务(如果有)"
if [ "$CLEANUP" = "y" ]; then
    echo "  2. 清理旧的Docker资源"
fi
echo "  3. 构建新的Docker镜像(需要3-5分钟)"
echo "  4. 启动所有服务"
echo "  5. 执行健康检查"
echo ""
read -p "确认开始部署? (y/n): " CONFIRM_DEPLOY
if [ "$CONFIRM_DEPLOY" != "y" ]; then
    log_info "部署已取消"
    exit 0
fi

echo ""
log_success "开始部署流程..."
sleep 2

# 检查是否在正确的目录
if [ ! -f "$COMPOSE_FILE" ]; then
    log_error "未找到 $COMPOSE_FILE"
    log_error "请确保在 $PROJECT_DIR 目录下执行此脚本"
    exit 1
fi

# 步骤1: 环境检查
log_step "步骤 1/7: 环境检查"

log_info "检查Docker..."
if ! command -v docker &> /dev/null; then
    log_error "Docker未安装,请先运行 scripts/docker-setup.sh"
    exit 1
fi
log_success "Docker已安装: $(docker --version)"

log_info "检查Docker Compose..."
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    log_error "Docker Compose未安装"
    exit 1
fi
log_success "Docker Compose已安装"

# 检查并安装Go（如果需要本地编译）
log_info "检查Go环境..."
if ! command -v go &> /dev/null; then
    log_warning "Go未安装，将使用Docker构建（推荐）"
    USE_DOCKER_BUILD=true
else
    GO_VERSION=$(go version | awk '{print $3}')
    log_success "Go已安装: $GO_VERSION"
    USE_DOCKER_BUILD=false
fi

log_success "配置文件存在"
log_success "环境检查通过"
sleep 1

# 步骤2: 创建目录结构
log_step "步骤 2/7: 创建目录结构"

log_info "创建必要目录..."
mkdir -p uploads logs backups nginx/ssl mysql/conf.d

# 设置权限
chmod 755 uploads logs backups
chmod 600 configs/config.yaml

log_success "目录创建完成:"
echo "  - uploads/   (上传文件)"
echo "  - logs/      (日志文件)"
echo "  - backups/   (数据库备份)"
echo "  - nginx/ssl/ (SSL证书)"
echo "  - mysql/conf.d/ (MySQL配置)"
sleep 1

# 步骤3: 停止旧服务
log_step "步骤 3/7: 停止旧服务"

log_info "检查是否有运行中的容器..."
if docker ps | grep -q "suyuan"; then
    log_warning "发现运行中的容器,准备停止..."
    docker compose -f $COMPOSE_FILE down
    log_success "旧服务已停止"
else
    log_info "没有运行中的容器"
fi
sleep 1

# 步骤4: 清理旧资源(根据前置确认)
log_step "步骤 4/7: 清理旧资源"

if [ "$CLEANUP" = "y" ]; then
    log_info "清理未使用的容器..."
    docker container prune -f
    
    log_info "清理未使用的镜像..."
    docker image prune -f
    
    log_info "清理未使用的网络..."
    docker network prune -f
    
    log_success "清理完成"
else
    log_info "跳过清理"
fi
sleep 1

# 步骤5: 构建镜像
log_step "步骤 5/7: 构建Docker镜像"

log_info "开始构建镜像(这可能需要3-5分钟)..."
log_info "正在下载基础镜像和编译代码..."
echo ""

# 显示构建进度 - 实时输出所有信息
docker compose -f $COMPOSE_FILE build --no-cache 2>&1 | tee /tmp/docker-build.log | while IFS= read -r line; do
    # 显示所有关键信息
    if echo "$line" | grep -qE "^Step [0-9]+/[0-9]+"; then
        # 显示构建步骤
        echo -e "  ${BLUE}→${NC} $line"
    elif echo "$line" | grep -qi "download"; then
        # 显示下载信息
        echo -e "  ${YELLOW}↓${NC} $line"
    elif echo "$line" | grep -qi "extract"; then
        # 显示解压信息
        echo -e "  ${GREEN}✓${NC} $line"
    elif echo "$line" | grep -qi "successfully built\|finished"; then
        # 成功完成
        echo -e "  ${GREEN}✓${NC} $line"
    elif echo "$line" | grep -qi "error\|failed"; then
        # 显示错误
        echo -e "  ${RED}✗${NC} $line"
    elif echo "$line" | grep -qE "^#|^=>"; then
        # 显示其他进度信息
        echo -e "  ${NC}$line${NC}"
    fi
done

# 检查构建结果
if docker images | grep -q "suyuan-api"; then
    log_success "镜像构建成功"
    IMAGE_SIZE=$(docker images suyuan-api --format "{{.Size}}")
    CREATED_TIME=$(docker images suyuan-api --format "{{.CreatedAt}}")
    log_info "镜像大小: $IMAGE_SIZE"
    log_info "创建时间: $CREATED_TIME"
else
    log_error "镜像构建失败"
    log_info "查看完整日志: cat /tmp/docker-build.log"
    exit 1
fi
sleep 1

# 步骤6: 启动服务
log_step "步骤 6/7: 启动服务"

log_info "启动所有服务..."
docker compose -f $COMPOSE_FILE up -d

if [ $? -ne 0 ]; then
    log_error "服务启动失败"
    log_info "查看错误日志:"
    docker compose -f $COMPOSE_FILE logs
    exit 1
fi

log_success "服务启动命令已执行"
log_info "等待服务初始化..."

# 显示启动进度
for i in $(seq 1 5); do
    echo -ne "\r  ${BLUE}→${NC} 等待中... ($i/5)"
    sleep 2
done
echo ""
log_success "服务初始化完成"
sleep 2

# 步骤7: 健康检查
log_step "步骤 7/7: 健康检查"

log_info "等待服务完全启动..."
for i in $(seq 1 15); do
    echo -ne "\r  ${BLUE}→${NC} 检查中... ($i/15)"
    sleep 2
done
echo ""

log_info "检查容器状态..."
docker compose -f $COMPOSE_FILE ps

echo ""
log_info "检查API服务..."
if curl -s http://localhost:8080/health | grep -q "healthy"; then
    log_success "API服务正常"
else
    log_warning "API服务可能还在启动中,请稍后检查"
fi

log_info "检查MySQL服务..."
if docker exec suyuan-mysql mysqladmin ping -h localhost &>/dev/null; then
    log_success "MySQL服务正常"
else
    log_warning "MySQL服务可能还在启动中"
fi

# 显示日志
echo ""
log_info "最近的服务日志:"
echo "--- API服务 ---"
docker compose -f $COMPOSE_FILE logs --tail=10 api 2>/dev/null || true
echo ""
echo "--- MySQL服务 ---"
docker compose -f $COMPOSE_FILE logs --tail=10 mysql 2>/dev/null || true

# 部署总结
echo ""
echo "=========================================="
echo -e "${GREEN}  ✓ 部署完成!${NC}"
echo "=========================================="
echo ""
echo "服务信息:"
echo "  - API地址:    http://localhost:8080"
echo "  - 健康检查:   http://localhost:8080/health"
echo "  - 数据库端口: 127.0.0.1:3306 (仅本地访问)"
echo ""
echo "容器列表:"
docker compose -f $COMPOSE_FILE ps --format "table {{.Name}}\t{{.Status}}\t{{.Ports}}"
echo ""
echo "常用命令:"
echo "  查看日志:     docker compose -f $COMPOSE_FILE logs -f"
echo "  重启服务:     docker compose -f $COMPOSE_FILE restart"
echo "  停止服务:     docker compose -f $COMPOSE_FILE down"
echo "  查看状态:     docker compose -f $COMPOSE_FILE ps"
echo "  进入MySQL:    docker exec -it suyuan-mysql mysql -u root -p"
echo "  进入API:      docker exec -it suyuan-api sh"
echo ""
echo "运维管理:"
echo "  使用监控脚本: ./monitor.sh"
echo ""
echo "注意事项:"
echo "  1. 首次启动可能需要1-2分钟初始化数据库"
echo "  2. 请确保微信小程序配置了正确的服务器域名"
echo "  3. 生产环境建议配置HTTPS(使用Nginx)"
echo "  4. 定期执行数据库备份: ./monitor.sh -> 选项7"
echo ""
echo "问题排查:"
echo "  查看完整日志: docker compose -f $COMPOSE_FILE logs -f"
echo "  检查资源使用: docker stats"
echo "  重启单个服务: docker compose -f $COMPOSE_FILE restart <service>"
echo ""
echo "=========================================="
echo "  部署时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
echo ""
