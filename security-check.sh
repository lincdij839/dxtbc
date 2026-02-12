#!/bin/bash

echo "================================"
echo "  容器安全检查"
echo "================================"
echo ""

WARNINGS=0

check_security() {
    local title="$1"
    local check_cmd="$2"
    local recommendation="$3"
    
    echo "检查: $title"
    if eval "$check_cmd"; then
        echo "  ✓ 通过"
    else
        echo "  ⚠ 警告: $recommendation"
        ((WARNINGS++))
    fi
    echo ""
}

echo "【1/5】LXD 安全配置..."
check_security \
    "LXD 隔离模式" \
    "sg lxd -c 'lxc profile show default | grep -q security.privileged.*false'" \
    "建议使用非特权容器"

check_security \
    "网络隔离" \
    "sg lxd -c 'lxc network list | grep -q lxdbr0'" \
    "建议配置独立的网络桥接"

echo "【2/5】容器权限检查..."
for container in my-arch my-debian my-kali my-fedora; do
    if sg lxd -c "lxc list | grep -q $container.*RUNNING"; then
        check_security \
            "$container 非特权模式" \
            "sg lxd -c 'lxc config show $container | grep -q security.privileged.*false'" \
            "容器应以非特权模式运行"
    fi
done

echo "【3/5】防火墙状态..."
check_security \
    "UFW 防火墙" \
    "command -v ufw &>/dev/null && sudo ufw status | grep -q active" \
    "建议启用 UFW 防火墙"

echo "【4/5】SSH 配置..."
for container in my-arch my-debian my-kali my-fedora; do
    if sg lxd -c "lxc list | grep -q $container.*RUNNING"; then
        check_security \
            "$container SSH 密码登录" \
            "sg lxd -c 'lxc exec $container -- grep -q \"^PasswordAuthentication no\" /etc/ssh/sshd_config 2>/dev/null'" \
            "建议禁用 SSH 密码登录，使用密钥认证"
    fi
done

echo "【5/5】更新状态..."
check_security \
    "系统更新" \
    "[ -f /var/lib/apt/periodic/update-success-stamp ] && [ \$(find /var/lib/apt/periodic/update-success-stamp -mtime -7) ]" \
    "建议定期更新系统"

echo "================================"
echo "  检查完成"
echo "================================"
echo "警告数量: $WARNINGS"
echo ""

if [ $WARNINGS -eq 0 ]; then
    echo "✓ 安全配置良好！"
else
    echo "⚠ 发现 $WARNINGS 个安全建议，请查看上述内容"
fi
