#!/bin/bash

BACKUP_DIR="$HOME/lxd-backups"
DATE=$(date +%Y%m%d_%H%M%S)

show_menu() {
    echo "================================"
    echo "  容器备份管理器"
    echo "================================"
    echo ""
    echo "1) 创建完整备份"
    echo "2) 创建增量备份"
    echo "3) 列出所有备份"
    echo "4) 恢复备份"
    echo "5) 删除旧备份"
    echo "6) 导出容器"
    echo "7) 导入容器"
    echo "8) 退出"
    echo ""
    read -p "请选择 (1-8): " choice
}

create_full_backup() {
    echo "创建完整备份..."
    mkdir -p "$BACKUP_DIR/full/$DATE"
    
    for container in my-arch my-debian my-kali my-fedora; do
        if sg lxd -c "lxc list | grep -q $container"; then
            echo "备份 $container..."
            sg lxd -c "lxc snapshot $container backup-$DATE"
            sg lxd -c "lxc export $container $BACKUP_DIR/full/$DATE/${container}.tar.gz --optimized-storage"
            echo "  ✓ $container 备份完成"
        fi
    done
    
    echo ""
    echo "✓ 完整备份已保存到: $BACKUP_DIR/full/$DATE"
}

create_incremental_backup() {
    echo "创建增量备份（快照）..."
    mkdir -p "$BACKUP_DIR/snapshots"
    
    for container in my-arch my-debian my-kali my-fedora; do
        if sg lxd -c "lxc list | grep -q $container"; then
            echo "创建 $container 快照..."
            sg lxd -c "lxc snapshot $container snap-$DATE"
            echo "  ✓ $container 快照创建完成"
        fi
    done
    
    echo ""
    echo "✓ 增量备份（快照）创建完成"
}

list_backups() {
    echo "【完整备份】"
    if [ -d "$BACKUP_DIR/full" ]; then
        ls -lh "$BACKUP_DIR/full"
    else
        echo "  无完整备份"
    fi
    
    echo ""
    echo "【容器快照】"
    for container in my-arch my-debian my-kali my-fedora; do
        if sg lxd -c "lxc list | grep -q $container"; then
            echo "$container 的快照:"
            sg lxd -c "lxc info $container | grep -A 20 Snapshots:"
        fi
    done
}

restore_backup() {
    echo "可用的备份:"
    ls -1 "$BACKUP_DIR/full" 2>/dev/null || echo "无可用备份"
    echo ""
    read -p "输入备份日期 (YYYYMMDD_HHMMSS): " backup_date
    read -p "输入容器名 (my-arch/my-debian/my-kali/my-fedora): " container
    
    if [ -f "$BACKUP_DIR/full/$backup_date/${container}.tar.gz" ]; then
        echo "恢复 $container..."
        sg lxd -c "lxc stop $container"
        sg lxd -c "lxc delete $container"
        sg lxd -c "lxc import $BACKUP_DIR/full/$backup_date/${container}.tar.gz"
        sg lxd -c "lxc start $container"
        echo "✓ 恢复完成"
    else
        echo "✗ 备份文件不存在"
    fi
}

delete_old_backups() {
    read -p "删除多少天前的备份? (默认 30): " days
    days=${days:-30}
    
    echo "删除 $days 天前的备份..."
    find "$BACKUP_DIR/full" -type d -mtime +$days -exec rm -rf {} \; 2>/dev/null
    echo "✓ 旧备份已删除"
}

export_container() {
    read -p "输入要导出的容器名: " container
    read -p "输入导出路径 (默认当前目录): " export_path
    export_path=${export_path:-.}
    
    echo "导出 $container..."
    sg lxd -c "lxc export $container $export_path/${container}_${DATE}.tar.gz"
    echo "✓ 导出完成: $export_path/${container}_${DATE}.tar.gz"
}

import_container() {
    read -p "输入要导入的文件路径: " import_file
    
    if [ -f "$import_file" ]; then
        echo "导入容器..."
        sg lxd -c "lxc import $import_file"
        echo "✓ 导入完成"
    else
        echo "✗ 文件不存在"
    fi
}

# 主循环
while true; do
    show_menu
    
    case $choice in
        1) create_full_backup ;;
        2) create_incremental_backup ;;
        3) list_backups ;;
        4) restore_backup ;;
        5) delete_old_backups ;;
        6) export_container ;;
        7) import_container ;;
        8) echo "退出"; exit 0 ;;
        *) echo "无效选项" ;;
    esac
    
    echo ""
    read -p "按回车继续..."
    clear
done
