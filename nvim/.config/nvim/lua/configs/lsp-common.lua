local M = {}

-- Capabilities с поддержкой nvim-cmp (сниппеты, resolve для автоимпортов и т.д.)
function M.capabilities()
  local caps = vim.lsp.protocol.make_client_capabilities()
  local ok, cmp_lsp = pcall(require, 'cmp_nvim_lsp')
  if ok then
    caps = vim.tbl_deep_extend('force', caps, cmp_lsp.default_capabilities())
  end
  return caps
end

-- Синхронно применяет source.organizeImports (нужно для gopls)
function M.organize_imports(client, bufnr)
  local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
  params.context = { only = { 'source.organizeImports' }, diagnostics = {} }
  local res = client:request_sync('textDocument/codeAction', params, 2000, bufnr)
  for _, action in ipairs(res and res.result or {}) do
    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

vim.api.nvim_create_user_command('AutoFormatToggle', function()
  vim.g.autoformat = (vim.g.autoformat == false)
  vim.notify('Автоформат при сохранении: ' .. (vim.g.autoformat == false and 'выкл' or 'вкл'))
end, {})

function M.on_attach(client, bufnr)
  -- Отступы настраиваются в ftplugin/<язык>.lua

  -- Маппинги буфера с описанием (видно в :Telescope keymaps)
  local function map(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { noremap = true, silent = true, buffer = bufnr, desc = desc })
  end

  -- LSP
  map('<Leader>ca', vim.lsp.buf.code_action, 'LSP: действия (code action)')
  map('<Leader>rn', vim.lsp.buf.rename, 'LSP: переименовать')
  map('<Leader>d', vim.diagnostic.open_float, 'LSP: показать ошибку под курсором')
  map('gd', vim.lsp.buf.definition, 'LSP: к определению')
  map('gD', vim.lsp.buf.declaration, 'LSP: к объявлению')
  map('gt', vim.lsp.buf.type_definition, 'LSP: к типу')
  map('gi', vim.lsp.buf.implementation, 'LSP: к реализации')
  map('gr', function()
    require('telescope.builtin').lsp_references()
  end, 'LSP: все использования')
  map('K', vim.lsp.buf.hover, 'LSP: документация')
  map('<C-k>', vim.lsp.buf.signature_help, 'LSP: сигнатура метода')
  -- <Leader>cf, а не <Leader>f: иначе конфликт с префиксом <Leader>ff/fg/... из telescope
  map('<Leader>cf', function() vim.lsp.buf.format({ async = true }) end, 'LSP: форматировать файл')

  -- Форматирование и организация импортов при сохранении (выключается :AutoFormatToggle)
  if client:supports_method('textDocument/formatting') then
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = vim.api.nvim_create_augroup('lsp_format_on_save_' .. bufnr, { clear = true }),
      buffer = bufnr,
      callback = function()
        if vim.g.autoformat == false then return end
        if client.name == 'gopls' then M.organize_imports(client, bufnr) end
        vim.lsp.buf.format({ bufnr = bufnr, id = client.id, timeout_ms = 2000 })
      end,
    })
  end

  map(']d', function()
    vim.diagnostic.jump({ count = 1, float = true })
  end, 'Диагностика: следующая')

  map('[d', function()
    vim.diagnostic.jump({ count = -1, float = true })
  end, 'Диагностика: предыдущая')
end

return M
