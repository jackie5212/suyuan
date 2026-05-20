#!/bin/bash

# 产品溯源系统 - 监控和维护脚本

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

COMPOSE_FILE="docker-compose.prod.yml"

show_menu() {
    echo "=========================================="
    echo "  产品溯源系统 - 运维管理"
    echo "=========================================="
    echo "1. 查看服务状态"
    echo "2. 查看实时日志"
    echo "3. 重启服务"
    echo "4. 停止服务"
    echo "5. 启动服务"
    echo "6. 查看资源使用"
    echo "7. 数据库备份"
    echo "8. 清理无用镜像"
    echo "9. 健康检查"
    echo "0. 退出"
    echo "=========================================="
}

check_status() {
    echo -e "${GREEN}服务状态:${NC}"
    docker-compose -f $COMPOSE_FILE ps
}

view_logs() {
    echo "输入要查看的服务 (api/mysql/nginx/all):"
    read service
    if [ "$service" == "all" ] || [ -z "$service" ]; then
        docker-compose -f $COMPOSE_FILE logs -f
    else
        docker-compose -f $COMPOSE_FILE logs -f $service
    fi
}

restart_service() {
    echo "重启所有服务..."
    docker-compose -f $COMPOSE_FILE restart
    echo -e "${GREEN}重启完成${NC}"
}

stop_service() {
    echo "停止所有服务..."
    docker-compose -f $COMPOSE_FILE down
    echo -e "${GREEN}服务已停止${NC}"
}

start_service() {
    echo "启动所有服务..."
    docker-compose -f $COMPOSE_FILE up -d
    echo -e "${GREEN}服务已启动${NC}"
}

view_resources() {
    echo -e "${GREEN}容器资源使用情况:${NC}"
    docker stats --no-stream
    echo ""
    echo -e "${GREEN}磁盘使用情况:${NC}"
    docker system df
}

backup_database() {
    BACKUP_DIR="./backups"
    mkdir -p $BACKUP_DIR
    
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    BACKUP_FILE="$BACKUP_DIR/suyuan_backup_$TIMESTAMP.sql"
    
    echo "正在备份数据库..."
    docker exec suyuan-mysql mysqldump -u root -pSuyuan@2026 suyuan > $BACKUP_FILE
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}备份成功: $BACKUP_FILE${NC}"
        
        # 保留最近7天的备份
        find $BACKUP_DIR -name "suyuan_backup_*.sql" -mtime +7 -delete
        echo "已清理7天前的备份"
    else
        echo -e "${RED}备份失败${NC}"
    fi
}

cleanup_images() {
    echo "清理无用的Docker镜像..."
    docker image prune -af
    echo -e "${GREEN}清理完成${NC}"
}

health_check() {
    echo "执行健康检查..."
    echo ""
    
    # 检查API服务
    echo -n "API服务: "
    if curl -s http://localhost:8080/health | grep -q "healthy"; then
        echo -e "${GREEN}正常${NC}"
    else
        echo -e "${RED}异常${NC}"
    fi
    
    # 检查MySQL
    echo -n "MySQL服务: "
    if docker exec suyuan-mysql mysqladmin ping -h localhost &>/dev/null; then
        echo -e "${GREEN}正常${NC}"
    else
        echo -e "${RED}异常${NC}"
    fi
    
    # 检查容器运行状态
    echo ""
    echo "容器运行状态:"
    docker-compose -f $COMPOSE_FILE ps
}

# 主循环
while true; do
    show_menu
    echo -n "请选择操作 [0-9]: "
    read choice
    
    case $choice in
        1) check_status ;;
        2) view_logs ;;
        3) restart_service ;;
        4) stop_service ;;
        5) start_service ;;
        6) view_resources ;;
        7) backup_database ;;
        8) cleanup_images ;;
        9) health_check ;;
        0) echo "退出"; exit 0 ;;
        *) echo -e "${RED}无效选项${NC}" ;;
    esac
    
    echo ""
    echo "按回车键继续..."
    read
done
