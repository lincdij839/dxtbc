#!/bin/bash

echo "================================"
echo "  更新容器启动脚本"
echo "================================"
echo ""

# 检查是否为 root
if [ "$EUID" -ne 0 ]; then
    echo "请使用 sudo 运行此脚本"
    echo "用法: sudo bash update-container-scripts.sh"
    exit 1
fi

# 复制修改后的脚本到系统目录
for script in my-arch my-debian my-kali my-fedora; do
    if [ -f "$script" ]; then
        echo "更新: $script"
        cp "$script" /usr/local/bin/
        chmod +x /usr/local/bin/$script
        echo "  ✓ 已更新 /usr/local/bin/$script"
    else
        echo "  ✗ 找不到 $script"
    fi
done

echo ""
echo "================================"
echo "  ✓ 更新完成！"
echo "================================"
echo ""
echo "现在可以使用以下命令进入容器："
echo "  my-arch   - 在新终端打开 Arch Linux"
echo "  my-debian - 在新终端打开 Debian"
echo "  my-fedora - 在新终端打开 Fedora"
echo "  my-kali   - 在新终端打开 Kali Linux"
echo ""
echo "提示：新终端窗口不会再闪退了！"
echo ""
