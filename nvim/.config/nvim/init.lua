-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require('configs.options')

-- Подсветка синтаксиса включается nvim-treesitter автоматически
-- для установленных парсеров (установка: :TSInstall <lang>).
require('onedark').setup { style = 'darker' }
require('onedark').load()

require('nvim-web-devicons').setup {
    default = true; -- Включить иконки по умолчанию
}


require('configs.nvim-tree')


vim.keymap.set('n', '<C-n>', '<Cmd>NvimTreeToggle<CR>', { silent = true, desc = "Дерево файлов" })
vim.keymap.set('n', '<C-e>', '<Cmd>NvimTreeFocus<CR>', { silent = true, desc = "Фокус на дерево" })

require('lualine').setup()

require('configs.nvim-jdtls')
require('configs.lua_lsp')

require('configs.cmp')
require("configs.luasnip")
require("configs.gopls")

-- Настройка Telescope
require("configs.telescope")

-- Git (gitsigns, diffview)
require("configs.git")

