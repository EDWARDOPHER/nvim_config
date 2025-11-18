" ==============================
" 基础设置
" ==============================
" 显示行号
set number
" 显示相对行号（可选，方便跳转）
" set relativenumber
" 高亮当前行
set cursorline
" 启用鼠标支持
set mouse=a
" 启用系统剪贴板
set clipboard=unnamed,unnamedplus
" 设置 tab 为 4 个空格
set tabstop=4
set shiftwidth=4
set expandtab

" ==============================
" Neovim 插件管理
" ==============================
call plug#begin('~/.local/share/nvim/plugged')

" NERDTree - 文件树浏览器
Plug 'preservim/nerdtree'

" CoC - Conquer of Completion
Plug 'neoclide/coc.nvim', {'branch': 'release'}

" fzf - 模糊查找
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

" 官方 LSP 客户端配置插件（可选，与 CoC 二选一）
" Plug 'neovim/nvim-lspconfig'

" 自动补全引擎（CoC 自带，以下可选）
" Plug 'hrsh7th/nvim-cmp'
" Plug 'hrsh7th/cmp-nvim-lsp'
" Plug 'hrsh7th/cmp-buffer'
" Plug 'hrsh7th/cmp-path'

" Treesitter（语法高亮 / 结构化）
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

" LSP UI 增强（可选）
" Plug 'nvimdev/lspsaga.nvim'
" snippet 插件（CoC 自带，可选）
" Plug 'L3MON4D3/LuaSnip'

call plug#end()

" ==============================
" NERDTree 配置
" ==============================
" 使用 :NT 命令打开 NERDTree
cmap NT :NERDTree<CR>

" 启动 Nvim 时如果没有打开文件，自动打开 NERDTree
autocmd VimEnter * if argc() == 0 | NERDTree | endif

" 使用 Ctrl-n 切换 NERDTree
nnoremap <C-n> :NERDTreeToggle<CR>

" 在 NERDTree 中定位当前文件
nnoremap <leader>nf :NERDTreeFind<CR>

" 当只剩 NERDTree 窗口时自动关闭
autocmd BufEnter * if winnr('$') == 1 && exists('b:NERDTree') && b:NERDTree.isTabTree() | quit | endif

" NERDTree 窗口大小
let g:NERDTreeWinSize=30

" 显示隐藏文件
let NERDTreeShowHidden=1

" 忽略特定文件
let NERDTreeIgnore=['\.pyc$', '\~$', '\.swp$', '\.git$', 'node_modules', '.DS_Store']

" ==============================
" CoC 配置
" ==============================

" 使用 Tab 和 Shift-Tab 切换补全选项
inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ CheckBackspace() ? "\<Tab>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

" 使用 Enter 确认补全
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm()
                              \: "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" 使用 Ctrl-Space 触发补全
inoremap <silent><expr> <c-space> coc#refresh()

" GoTo 代码导航
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)

" 使用 K 显示文档
nnoremap <silent> K :call ShowDocumentation()<CR>

function! ShowDocumentation()
  if CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    call feedkeys('K', 'in')
  endif
endfunction

" 高亮当前符号
autocmd CursorHold * silent call CocActionAsync('highlight')

" 重命名符号
nmap <leader>rn <Plug>(coc-rename)

" 格式化选中代码
xmap <leader>f  <Plug>(coc-format-selected)
nmap <leader>f  <Plug>(coc-format-selected)

" 应用代码操作
xmap <leader>a  <Plug>(coc-codeaction-selected)
nmap <leader>a  <Plug>(coc-codeaction-selected)

" 代码操作
nmap <leader>ac  <Plug>(coc-codeaction)
nmap <leader>qf  <Plug>(coc-fix-current)

" 诊断导航
nmap <silent> [g <Plug>(coc-diagnostic-prev)
nmap <silent> ]g <Plug>(coc-diagnostic-next)

" 显示所有诊断
nnoremap <silent><nowait> <space>a  :<C-u>CocList diagnostics<cr>
" 管理扩展
nnoremap <silent><nowait> <space>e  :<C-u>CocList extensions<cr>
" 显示命令
nnoremap <silent><nowait> <space>c  :<C-u>CocList commands<cr>
" 查找当前文档的符号
nnoremap <silent><nowait> <space>o  :<C-u>CocList outline<cr>
" 搜索工作区符号
nnoremap <silent><nowait> <space>s  :<C-u>CocList -I symbols<cr>

" 在正常模式下格式化整个文件
nmap <leader>F :call CocAction('format')<CR>

" ==============================
" fzf 配置
" ==============================
" 设置 fzf 命令为使用 ripgrep（如果可用）
if executable('rg')
  let $FZF_DEFAULT_COMMAND = 'rg --files --hidden --follow --glob "!.git/*"'
endif

" fzf 快捷键
nnoremap <C-p> :Files<CR>
nnoremap <C-f> :Rg<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>h :History<CR>
nnoremap <leader>l :Lines<CR>
nnoremap <leader>bl :BLines<CR>
nnoremap <leader>t :Tags<CR>
nnoremap <leader>m :Marks<CR>
nnoremap <leader>w :Windows<CR>
nnoremap <leader>gc :Commits<CR>
nnoremap <leader>gs :GFiles?<CR>

" fzf 窗口配置
let g:fzf_layout = { 'down': '~40%' }

" 自定义 fzf 颜色匹配当前配色方案
let g:fzf_colors =
\ { 'fg':      ['fg', 'Normal'],
  \ 'bg':      ['bg', 'Normal'],
  \ 'hl':      ['fg', 'Comment'],
  \ 'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
  \ 'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
  \ 'hl+':     ['fg', 'Statement'],
  \ 'info':    ['fg', 'PreProc'],
  \ 'border':  ['fg', 'Ignore'],
  \ 'prompt':  ['fg', 'Conditional'],
  \ 'pointer': ['fg', 'Exception'],
  \ 'marker':  ['fg', 'Keyword'],
  \ 'spinner': ['fg', 'Label'],
  \ 'header':  ['fg', 'Comment'] }

" ==============================
" Treesitter 配置
" ==============================
lua << EOF
require'nvim-treesitter.configs'.setup {
  ensure_installed = { "go", "c", "cpp", "lua", "python", "javascript", "typescript" },
  highlight = {
    enable = true,
  },
}
EOF
