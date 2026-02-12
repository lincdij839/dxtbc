#!/bin/bash

echo "================================"
echo "  容器资源监控"
echo "================================"
echo ""

# 显示所有容器的资源使用情况
sg lxd -c "lxc list --format=table"

echo ""
echo "【CPU 和内存使用】"
echo "容器名称          CPU使用    内存使用    磁盘使用"
echo "------------------------------------------------"

for container in my-arch my-debian my-kali my-fedora; do
    if sg lxd -c "lxc list | grep -q $container.*RUNNING"; then
        # 获取 CPU 使用率
        cpu=$(sg lxd -c "lxc exec $container -- top -bn1 | grep 'Cpu(s)' | awk '{print \$2}'" 2>/dev/null || echo "N/A")
        
        # 获取内存使用
        mem=$(sg lxd -c "lxc exec $container -- free -h | grep Mem | awk '{print \$3\"/\"\$2}'" 2>/dev/null || echo "N/A")
        
        # 获取磁盘使用
        disk=$(sg lxd -c "lxc exec $container -- df -h / | tail -1 | awk '{print \$3\"/\"\$2}'" 2>/dev/null || echo "N/A")
        
        printf "%-15s  %-10s %-12s %-12s\n" "$container" "$cpu" "$mem" "$disk"
    fi
done

echo ""
echo "【网络统计】"
sg lxd -c "lxc network list"

echo ""
echo "【存储池】"
sg lxd -c "lxc storage list"

echo ""
echo "提示: 使用 'set-limits <容器名> <内存MB> <CPU核心>' 来限制资源"
