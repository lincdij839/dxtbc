#!/bin/bash

echo "重组文档结构..."

# 创建文档目录
mkdir -p docs/{installation,usage,development}

# 移动安装相关文档
[ -f ONLINE-INSTALL.md ] && mv ONLINE-INSTALL.md docs/installation/
[ -f LOCAL-INSTALL.md ] && mv LOCAL-INSTALL.md docs/installation/
[ -f QUICK-INSTALL.md ] && mv QUICK-INSTALL.md docs/installation/
[ -f INSTALL-TOOLS.md ] && mv INSTALL-TOOLS.md docs/installation/

# 移动开发相关文档
[ -f GITHUB-PAGES-SETUP.md ] && mv GITHUB-PAGES-SETUP.md docs/development/
[ -f CREATE-APT-REPO.md ] && mv CREATE-APT-REPO.md docs/development/
[ -f PUBLISH-TO-APT.md ] && mv PUBLISH-TO-APT.md docs/development/

# 移动使用相关文档
[ -f FAQ.md ] && mv FAQ.md docs/usage/
[ -f COMPARISON.md ] && mv COMPARISON.md docs/usage/
[ -f KALI-TOOLS.md ] && mv KALI-TOOLS.md docs/usage/
[ -f TOOLS-SUMMARY.md ] && mv TOOLS-SUMMARY.md docs/usage/
[ -f UPDATE-NOTES.md ] && mv UPDATE-NOTES.md docs/usage/
[ -f FINAL-INSTRUCTIONS.md ] && mv FINAL-INSTRUCTIONS.md docs/usage/
[ -f IMPROVEMENT-PLAN.md ] && mv IMPROVEMENT-PLAN.md docs/development/

# 更新 README.md 中的链接
if [ -f README.md ]; then
    sed -i 's|\[在线安装指南\](ONLINE-INSTALL.md)|[在线安装指南](docs/installation/ONLINE-INSTALL.md)|g' README.md
    sed -i 's|\[工具安装指南\](INSTALL-TOOLS.md)|[工具安装指南](docs/installation/INSTALL-TOOLS.md)|g' README.md
    sed -i 's|\[Kali 工具说明\](KALI-TOOLS.md)|[Kali 工具说明](docs/usage/KALI-TOOLS.md)|g' README.md
fi

echo "✓ 文档重组完成"
echo ""
echo "新的文档结构:"
echo "  docs/"
echo "    ├── installation/  - 安装相关文档"
echo "    ├── usage/         - 使用相关文档"
echo "    └── development/   - 开发相关文档"

