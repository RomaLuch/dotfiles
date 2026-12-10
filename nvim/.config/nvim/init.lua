-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Подсветка синтаксиса включается nvim-treesitter автоматически
-- для установленных парсеров (установка: :TSInstall <lang>).
require('onedark').setup { style = 'darker' }
require('onedark').load()

require('nvim-web-devicons').setup {
    default = true; -- Включить иконки по умолчанию
}


require('configs.nvim-tree')


vim.api.nvim_set_keymap('n', '<C-n>', ':NvimTreeToggle<CR>', {
  noremap = true,
  silent = true
})

vim.api.nvim_set_keymap('n', '<C-e>', ':NvimTreeFocus<CR>', {
  noremap = true,
  silent = true
})

require('lualine').setup()

require('configs.nvim-jdtls')
require('configs.lua_lsp')

require('configs.cmp')
require("configs.luasnip")
require("configs.gopls")

-- Настройка Telescope
require("configs.telescope")

