-- Git: подсветка изменений (gitsigns) и diff/история (diffview).
-- Плагины ставятся как сабмодули в pack/vendor/start; без них файл тихо ничего не делает.

local ok_gs, gitsigns = pcall(require, 'gitsigns')
if ok_gs then
  gitsigns.setup({
    signs = {
      add          = { text = '▎' },
      change       = { text = '▎' },
      delete       = { text = '▁' },
      topdelete    = { text = '▔' },
      changedelete = { text = '▎' },
      untracked    = { text = '▎' },
    },
    current_line_blame = false, -- включается <leader>gB
    current_line_blame_opts = { delay = 300 },
    on_attach = function(bufnr)
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
      end

      -- Переход между изменениями
      map('n', ']c', function()
        if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else gitsigns.nav_hunk('next') end
      end, 'Следующее изменение')
      map('n', '[c', function()
        if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else gitsigns.nav_hunk('prev') end
      end, 'Предыдущее изменение')

      -- Работа с блоками изменений
      map('n', '<leader>gp', gitsigns.preview_hunk, 'Показать изменение')
      map('n', '<leader>gs', gitsigns.stage_hunk, 'Stage/unstage блок')
      map('n', '<leader>gr', gitsigns.reset_hunk, 'Откатить блок')
      map('v', '<leader>gs', function() gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'Stage выделенное')
      map('v', '<leader>gr', function() gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'Откатить выделенное')
      map('n', '<leader>gS', gitsigns.stage_buffer, 'Stage весь файл')
      map('n', '<leader>gR', gitsigns.reset_buffer, 'Откатить весь файл')

      -- Blame (как Annotate в IDEA)
      map('n', '<leader>a', function() gitsigns.blame_line({ full = true }) end, 'Blame строки')
      map('n', '<leader>gB', gitsigns.toggle_current_line_blame, 'Blame в конце строки (вкл/выкл)')

      -- Выделение блока как текстового объекта: vih / dih
      map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, 'Блок изменения')
    end,
  })
end

local ok_dv = pcall(require, 'diffview')
if ok_dv then
  require('diffview').setup({})
  vim.keymap.set('n', '<leader>gd', '<Cmd>DiffviewOpen<CR>', { desc = 'Все изменения (diff)' })
  vim.keymap.set('n', '<leader>h', '<Cmd>DiffviewFileHistory %<CR>', { desc = 'История файла' })
  vim.keymap.set('n', '<leader>gH', '<Cmd>DiffviewFileHistory<CR>', { desc = 'История репозитория' })
  vim.keymap.set('n', '<leader>gq', '<Cmd>DiffviewClose<CR>', { desc = 'Закрыть diff' })
end
