#!/bin/bash

# Neovim 配置备份脚本

set -e

BACKUP_DIR="$HOME/nvim-backup-$(date +%Y%m%d-%H%M%S)"

echo "📦 备份 Neovim 配置到 $BACKUP_DIR"

# 创建备份目录
mkdir -p "$BACKUP_DIR"

# 备份配置文件
if [ -d "$HOME/.config/nvim" ]; then
    echo "  - 备份配置文件..."
    cp -r "$HOME/.config/nvim/"*.{vim,json,md} "$BACKUP_DIR/" 2>/dev/null || true
else
    echo "❌ 配置目录不存在: $HOME/.config/nvim"
    exit 1
fi

# 列出 CoC 扩展
if command -v nvim &> /dev/null; then
    echo "  - 导出 CoC 扩展列表..."
    nvim -c "CocList extensions" -c "w! $BACKUP_DIR/coc-extensions.txt" -c "qall" 2>/dev/null || true
fi

# 创建配置清单
echo "  - 创建配置清单..."
cat > "$BACKUP_DIR/README.md" << 'EOREADME'
# Neovim 配置备份

## 文件清单

- `init.vim` - 主配置文件
- `coc-settings.json` - CoC 配置
- `coc-extensions.txt` - CoC 扩展列表

## 恢复方法

### 方法 1: 使用自动脚本

```bash
# 复制配置文件
cp init.vim coc-settings.json ~/.config/nvim/

# 运行安装脚本
./setup-nvim.sh
```

### 方法 2: 手动恢复

```bash
# 1. 复制配置文件
mkdir -p ~/.config/nvim
cp init.vim coc-settings.json ~/.config/nvim/

# 2. 安装 vim-plug
sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'

# 3. 安装插件
nvim +PlugInstall +qall

# 4. 安装 CoC 扩展（根据 coc-extensions.txt）
nvim -c "CocInstall -sync coc-go coc-clangd coc-pyright coc-json" -c "qall"
```

## 依赖项

确保安装以下依赖：

- Neovim >= 0.9.0
- Node.js >= 18.0
- ripgrep
- fd
- git

**备份时间**: $(date)
EOREADME

# 打包
echo "  - 打包配置文件..."
cd "$HOME"
tar -czf "${BACKUP_DIR}.tar.gz" -C "$(dirname $BACKUP_DIR)" "$(basename $BACKUP_DIR)"

echo ""
echo "✅ 备份完成！"
echo ""
echo "📁 备份位置:"
echo "   目录: $BACKUP_DIR"
echo "   压缩包: ${BACKUP_DIR}.tar.gz"
echo ""
echo "💡 迁移到新系统："
echo "   1. 复制 ${BACKUP_DIR}.tar.gz 到新机器"
echo "   2. 解压: tar -xzf nvim-backup-*.tar.gz"
echo "   3. 运行: cd nvim-backup-*/ && cat README.md"
