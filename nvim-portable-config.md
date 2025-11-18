# Neovim 可移植配置方案

> 快速在全新系统上部署你的 Neovim 配置

## 📦 配置文件清单

需要备份和迁移的文件：

```
~/.config/nvim/
├── init.vim              # 主配置文件（必需）
├── coc-settings.json     # CoC 配置（必需）
├── INSTALL_GUIDE.md      # 安装指南（可选）
└── COC_SETUP.md          # CoC 说明（可选）
```

## 🚀 一键迁移脚本

### 方案 1: 使用 Git 仓库（推荐）

创建 Git 仓库管理配置：

```bash
# 在当前机器上
cd ~/.config/nvim
git init
git add init.vim coc-settings.json *.md
git commit -m "Initial nvim config"
git remote add origin https://github.com/YOUR_USERNAME/nvim-config.git
git push -u origin main

# 在新机器上
git clone https://github.com/YOUR_USERNAME/nvim-config.git ~/.config/nvim
```

### 方案 2: 自动化安装脚本

保存以下脚本为 `setup-nvim.sh`：

```bash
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
        sudo yum install -y neovim nodejs npm ripgrep fd-find bat git curl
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
    git clone "$1" ~/.config/nvim
else
    echo "⚠️  请手动复制 init.vim 和 coc-settings.json 到 ~/.config/nvim/"
    echo "   或重新运行: ./setup-nvim.sh https://github.com/YOUR_REPO/nvim-config.git"
    exit 0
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
    nvim -c "CocInstall -sync coc-clangd" -c "qall"
fi

# Python
if command -v python3 &> /dev/null; then
    echo "  - 安装 pyright..."
    nvim -c "CocInstall -sync coc-pyright" -c "qall"
fi

# JSON
echo "  - 安装 coc-json..."
nvim -c "CocInstall -sync coc-json" -c "qall"

# 7. 验证安装
echo "✅ 安装完成！"
echo ""
echo "🔍 验证安装..."
nvim --version | head -n 1
echo ""
echo "📝 配置文件位置: ~/.config/nvim/"
echo "🎉 现在可以运行 'nvim' 开始使用了！"
echo ""
echo "💡 提示："
echo "   - 运行 :checkhealth 检查健康状态"
echo "   - 运行 :CocInfo 查看 CoC 信息"
echo "   - 按 Ctrl+p 开始搜索文件"
```

使用方法：

```bash
# 给脚本执行权限
chmod +x setup-nvim.sh

# 从 Git 仓库安装
./setup-nvim.sh https://github.com/YOUR_USERNAME/nvim-config.git

# 或手动复制配置文件后安装
./setup-nvim.sh
```

### 方案 3: 手动迁移步骤

如果不想用自动化脚本，按以下步骤操作：

#### 步骤 1: 备份配置文件

在原机器上：

```bash
# 创建备份目录
mkdir ~/nvim-backup
cd ~/nvim-backup

# 复制配置文件
cp ~/.config/nvim/init.vim .
cp ~/.config/nvim/coc-settings.json .
cp ~/.config/nvim/*.md . 2>/dev/null || true

# 打包
tar -czf nvim-config.tar.gz *.vim *.json *.md 2>/dev/null || true

# 通过 U 盘、云盘或其他方式传输 nvim-config.tar.gz
```

#### 步骤 2: 在新机器上安装依赖

```bash
# macOS
brew install neovim node ripgrep fd bat git

# Ubuntu/Debian
sudo apt update
sudo apt install -y neovim nodejs npm ripgrep fd-find bat git curl

# CentOS/RHEL
sudo yum install -y neovim nodejs npm ripgrep git curl
```

#### 步骤 3: 安装 vim-plug

```bash
sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
```

#### 步骤 4: 恢复配置

```bash
# 解压配置
cd ~/nvim-backup
tar -xzf nvim-config.tar.gz

# 创建配置目录并复制文件
mkdir -p ~/.config/nvim
cp init.vim coc-settings.json ~/.config/nvim/
cp *.md ~/.config/nvim/ 2>/dev/null || true
```

#### 步骤 5: 安装插件

```bash
nvim +PlugInstall +qall
```

#### 步骤 6: 安装语言服务器

```bash
# Go
go install golang.org/x/tools/gopls@latest
nvim -c "CocInstall -sync coc-go" -c "qall"

# C/C++ (macOS)
brew install llvm
nvim -c "CocInstall -sync coc-clangd" -c "qall"

# C/C++ (Linux)
sudo apt install clangd
nvim -c "CocInstall -sync coc-clangd" -c "qall"

# Python
nvim -c "CocInstall -sync coc-pyright" -c "qall"

# JSON
nvim -c "CocInstall -sync coc-json" -c "qall"
```

## 🔧 配置说明

### 核心组件

你的配置包含以下核心组件：

1. **插件管理器**: vim-plug
2. **代码补全**: CoC (Conquer of Completion)
3. **文件浏览**: NERDTree
4. **模糊搜索**: fzf + fzf.vim
5. **语法高亮**: nvim-treesitter

### 已安装的插件

根据你的配置，以下插件会被自动安装：

- `preservim/nerdtree` - 文件树
- `neoclide/coc.nvim` - LSP 和自动补全
- `junegunn/fzf` - 模糊搜索引擎
- `junegunn/fzf.vim` - fzf 的 Vim 集成
- `nvim-treesitter/nvim-treesitter` - 语法解析和高亮

### 语言支持

你的配置支持以下语言：

- **Go**: gopls + coc-go
- **C/C++**: clangd + coc-clangd
- **Python**: pyright + coc-pyright
- **JavaScript/TypeScript**: Treesitter 高亮
- **JSON**: coc-json

## 📋 快速参考

### 常用快捷键

```
文件操作:
  Ctrl+p    - 搜索文件
  Ctrl+f    - 搜索内容
  Ctrl+n    - 切换文件树

代码导航:
  gd        - 跳转到定义
  gr        - 查找引用
  K         - 显示文档
  [g / ]g   - 上/下一个诊断

代码补全:
  Tab       - 下一个补全项
  Shift+Tab - 上一个补全项
  Enter     - 确认补全

代码操作:
  \rn       - 重命名
  \F        - 格式化文件
```

## ✅ 验证安装

运行以下命令确认安装成功：

```bash
# 检查 Neovim 版本
nvim --version

# 检查健康状态
nvim +checkhealth +qall

# 检查 CoC 状态
nvim +CocInfo +qall

# 检查已安装的插件
ls ~/.local/share/nvim/plugged/

# 检查 CoC 扩展
nvim -c "CocList extensions" -c "qall"
```

## 🐛 故障排除

### 问题 1: 插件安装失败

```bash
# 删除旧的插件并重新安装
rm -rf ~/.local/share/nvim/plugged
nvim +PlugInstall +qall
```

### 问题 2: CoC 不工作

```bash
# 重新安装 CoC 扩展
rm -rf ~/.config/coc
nvim -c "CocInstall -sync coc-go coc-clangd coc-pyright coc-json" -c "qall"
```

### 问题 3: 语言服务器找不到

```bash
# 确保语言服务器在 PATH 中
which gopls
which clangd

# 如果没有，重新安装
go install golang.org/x/tools/gopls@latest
```

### 问题 4: fzf 搜索不工作

```bash
# 确保安装了 ripgrep
which rg

# 如果没有
brew install ripgrep  # macOS
sudo apt install ripgrep  # Linux
```

## 🎯 最佳实践

### 1. 使用版本控制

将配置文件托管在 Git 仓库，方便同步和版本管理：

```bash
cd ~/.config/nvim
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/nvim-config.git
git push -u origin main
```

### 2. 定期更新

```bash
# 更新插件
nvim +PlugUpdate +qall

# 更新 CoC 扩展
nvim -c "CocUpdate" -c "qall"

# 更新 Treesitter
nvim -c "TSUpdate" -c "qall"
```

### 3. 备份 CoC 扩展列表

```bash
# 查看已安装的扩展
nvim -c "CocList extensions" -c "qall"

# 导出扩展列表
echo "coc-go coc-clangd coc-pyright coc-json" > ~/.config/nvim/coc-extensions.txt
```

### 4. 跨平台兼容

在 `init.vim` 中添加平台检测：

```vim
" 检测操作系统
if has('mac')
    " macOS 特定配置
elseif has('unix')
    " Linux 特定配置
endif
```

## 📚 扩展配置

### 添加新语言支持

编辑 `coc-settings.json`：

```json
{
  "languageserver": {
    "rust": {
      "command": "rust-analyzer",
      "filetypes": ["rust"],
      "rootPatterns": ["Cargo.toml"]
    }
  }
}
```

### 自定义快捷键

在 `init.vim` 中添加：

```vim
" 保存文件
nnoremap <leader>w :w<CR>

" 快速退出
nnoremap <leader>q :q<CR>

" 分屏导航
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
```

## �� 相关资源

- [你的 INSTALL_GUIDE.md](~/.config/nvim/INSTALL_GUIDE.md)
- [Neovim 官方文档](https://neovim.io/doc/)
- [CoC.nvim Wiki](https://github.com/neoclide/coc.nvim/wiki)

---

**生成时间**: 2025-11-18  
**当前配置版本**: Neovim 0.11.5  
**配置来源**: /Users/tony/.config/nvim
