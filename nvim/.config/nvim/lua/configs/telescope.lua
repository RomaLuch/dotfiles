-- ~/.config/nvim/lua/configs/telescope.lua

local builtin = require('telescope.builtin')
local telescope = require('telescope')

telescope.setup {
  defaults = {
    file_ignore_patterns = { "node_modules", "%.git/" },
    prompt_prefix = "🔍 ",
    selection_caret = "▶ ",
    entry_prefix = "  ",
    initial_mode = "insert",
    selection_strategy = "reset",
    sorting_strategy = "ascending",
    layout_strategy = "horizontal",
    layout_config = {
      horizontal = {
        prompt_position = "top",
        preview_width = 0.5,
      },
      width = 0.87,
      height = 0.80,
    },
  },
  pickers = {
    -- Можно кастомизировать отдельные пикеры позже
  },
  extensions = {
    -- Например: fzf, frecency и т.д.
  },
}

-- Горячие клавиши
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = "🔍 Найти файл",  silent = true })
vim.keymap.set('n', '<leader>fg', builtin.live_grep,  { desc = "🔍 Поиск по тексту", silent = true })
vim.keymap.set('n', '<leader>fb', builtin.buffers,   { desc = "📋 Открытые буферы", silent = true })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = "📘 Справка", silent = true })

-- Навигация как в IDEA
vim.keymap.set('n', '<leader>fr', builtin.oldfiles, { desc = "Недавние файлы", silent = true })
vim.keymap.set('n', '<leader>o', builtin.lsp_document_symbols, { desc = "Структура файла", silent = true })
vim.keymap.set('n', '<leader>fs', builtin.lsp_dynamic_workspace_symbols, { desc = "Символы проекта", silent = true })
vim.keymap.set('n', '<leader>fd', function() builtin.diagnostics({ bufnr = 0 }) end, { desc = "Ошибки в файле", silent = true })
vim.keymap.set('n', '<leader>fD', builtin.diagnostics, { desc = "Ошибки в проекте", silent = true })
vim.keymap.set('n', '<leader>fR', builtin.resume, { desc = "Повторить последний поиск", silent = true })
vim.keymap.set('n', '<leader>fw', builtin.grep_string, { desc = "Поиск слова под курсором", silent = true })
vim.keymap.set('n', '<leader>fm', builtin.git_status, { desc = "Изменённые файлы (git)", silent = true })
vim.keymap.set('n', '<leader>fc', builtin.git_commits, { desc = "Коммиты", silent = true })
vim.keymap.set('n', '<leader>fC', builtin.git_bcommits, { desc = "Коммиты текущего файла", silent = true })
vim.keymap.set('n', '<leader>km', builtin.keymaps, { desc = "Все маппинги", silent = true })
