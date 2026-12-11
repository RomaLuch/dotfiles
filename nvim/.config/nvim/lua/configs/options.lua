local opt = vim.opt

-- Внешний вид
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.termguicolors = true
opt.scrolloff = 5          -- как "set so=5" в .ideavimrc
opt.wrap = false

-- Поиск
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true

-- Окна
opt.splitright = true
opt.splitbelow = true

-- Система
opt.clipboard = "unnamedplus"
opt.undofile = true        -- история отмен между сессиями
opt.swapfile = false
opt.updatetime = 250       -- быстрее диагностика и подсветка
opt.timeoutlen = 400       -- ожидание продолжения маппинга с <leader>

-- Отступы по умолчанию (для Go/Java переопределяются в ftplugin/)
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true

-- Подсветка скопированного, как highlightedyank в IdeaVim
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank() end,
})
