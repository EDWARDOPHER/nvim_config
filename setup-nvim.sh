#!/bin/bash

set -e

echo "🚀 开始安装 Neovim 配置..."

# 检测操作系统
OS="$(uname -s)"

# 1. 安装基础依赖
echo "📦 安装基础依赖..."
if [[ "$OS" == "Darwin" ]]; then
    # macOS
    if ! command -v brew &> /dev/null; then
        echo "请先安装 Homebrew: https://brew.sh"
        exit 1
    fi
    brew install neovim node ripgrep fd bat git
elif [[ "$OS" == "Linux" ]]; then
    # Linux
    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y neovim nodejs npm ripgrep fd-find bat git curl
    elif command -v yum &> /dev/null; then
        sudo yum install -y neovim nodejs npm ripgrep git curl
    else
        echo "不支持的 Linux 发行版"
        exit 1
    fi
else
    echo "不支持的操作系统: $OS"
    exit 1
fi

# 2. 安装 vim-plug
echo "📥 安装 vim-plug..."
sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'

# 3. 创建配置目录
echo "📁 创建配置目录..."
mkdir -p ~/.config/nvim

# 4. 下载配置文件（如果使用 Git 仓库）
if [ -n "$1" ]; then
    echo "📥 从 Git 仓库下载配置..."
    if [ -d ~/.config/nvim/.git ]; then
        echo "配置目录已存在，跳过克隆"
    else
        git clone "$1" ~/.config/nvim
    fi
else
    echo "未检测到指定github仓库...(如有需要，请手动指定或者修改github仓库)"
    echo "⚠️  请手动复制 init.vim 和 coc-settings.json 到 ~/.config/nvim/"
    echo "   或重新运行: ./setup-nvim.sh https://github.com/YOUR_REPO/nvim-config.git"
    read -p "按 Enter 继续（如果已手动复制配置文件）或 Ctrl+C 退出..."
fi

# 5. 安装插件
echo "🔌 安装 Neovim 插件..."
nvim +PlugInstall +qall

# 6. 安装语言服务器
echo "🔧 安装语言服务器..."

# Go
if command -v go &> /dev/null; then
    echo "  - 安装 gopls..."
    go install golang.org/x/tools/gopls@latest
    nvim -c "CocInstall -sync coc-go" -c "qall"
else
    echo "  ⚠️  未检测到 Go，跳过 gopls 安装"
fi

# C/C++
if [[ "$OS" == "Darwin" ]]; then
    if ! command -v clangd &> /dev/null; then
        echo "  - 安装 clangd..."
        brew install llvm
    fi
elif command -v apt-get &> /dev/null; then
    sudo apt-get install -y clangd
fi
if command -v clangd &> /dev/null; then
    echo "  - 配置 coc-clangd..."
    nvim -c "CocInstall -sync coc-clangd" -c "qall"
else
    echo "  ⚠️  未检测到 clangd，跳过安装"
fi

# Python
if command -v python3 &> /dev/null; then
    echo "  - 安装 pyright..."
    nvim -c "CocInstall -sync coc-pyright" -c "qall"
else
    echo "  ⚠️  未检测到 Python，跳过 pyright 安装"
fi

# JSON
echo "  - 安装 coc-json..."
nvim -c "CocInstall -sync coc-json" -c "qall"

# 7. 验证安装
echo ""
echo "✅ 安装完成！"
echo ""
echo "🔍 验证安装..."
nvim --version | head -n 1
echo ""
echo "📝 配置文件位置: ~/.config/nvim/"
echo "🎉 现在可以运行 'nvim' 开始使用了！"
echo ""
echo "💡 提示："
echo "   - 运行 'nvim +checkhealth' 检查健康状态"
echo "   - 运行 'nvim +CocInfo' 查看 CoC 信息"
echo "   - 按 Ctrl+p 开始搜索文件"
echo "   - 按 Ctrl+n 打开文件树"
