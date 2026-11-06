-- Native LSP, replacing coc.nvim. Same keys as the old coc mappings.
local servers = { 'ts_ls', 'eslint', 'basedpyright', 'lua_ls', 'bashls', 'neocmake', 'jsonls' }

local function on_attach(ev)
  local buf = ev.buf
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
  end

  map('n', '[g', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'prev diagnostic')
  map('n', ']g', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'next diagnostic')
  map('n', 'gd', vim.lsp.buf.definition, 'definition')
  map('n', 'gy', vim.lsp.buf.implementation, 'implementation')
  map('n', 'gr', vim.lsp.buf.references, 'references')
  map('n', 'K', vim.lsp.buf.hover, 'hover')
  map('n', '<leader>rn', vim.lsp.buf.rename, 'rename')
  -- cpp.vim maps <leader>f to :MyClangFormat (monorepo-aware); keep that.
  if vim.bo[buf].filetype ~= 'cpp' then
    map({ 'n', 'x' }, '<leader>f', function() vim.lsp.buf.format({ async = true }) end, 'format')
  end
  map({ 'n', 'x' }, '<leader>a', vim.lsp.buf.code_action, 'code action')
  map('n', '<leader>ac', vim.lsp.buf.code_action, 'code action (line)')
  map('n', '<leader>qf', function()
    -- no `diagnostics` key: nvim then sends the diagnostics at the cursor,
    -- which servers need to offer their fixes
    vim.lsp.buf.code_action({ context = { only = { 'quickfix' } }, apply = true })
  end, 'quick fix')
  map('n', '<leader>o', vim.lsp.buf.document_symbol, 'document symbols')
  map('n', '<leader>O', vim.lsp.buf.workspace_symbol, 'workspace symbols')
  -- Incremental selection (coc-range-select).
  map({ 'n', 'x' }, '<Tab>', function() vim.lsp.buf.selection_range(vim.v.count1) end, 'expand selection')
  map('x', '<S-Tab>', function() vim.lsp.buf.selection_range(-vim.v.count1) end, 'shrink selection')

  -- Highlight the symbol under the cursor (was CocActionAsync('highlight')).
  if client and client:supports_method('textDocument/documentHighlight', buf) then
    local g = vim.api.nvim_create_augroup('MyLspHighlight' .. buf, { clear = true })
    vim.api.nvim_create_autocmd('CursorHold', { group = g, buffer = buf, callback = vim.lsp.buf.document_highlight })
    vim.api.nvim_create_autocmd('CursorMoved', { group = g, buffer = buf, callback = vim.lsp.buf.clear_references })
  end

  -- eslint fix-all on save (was eslint.autoFixOnSave).
  if client and client.name == 'eslint' then
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = vim.api.nvim_create_augroup('MyEslintFix' .. buf, { clear = true }),
      buffer = buf,
      callback = function()
        if vim.fn.exists(':LspEslintFixAll') == 2 then vim.cmd('LspEslintFixAll') end
      end,
    })
  end
end

return {
  { 'mason-org/mason.nvim', lazy = false, opts = {} },
  {
    'mason-org/mason-lspconfig.nvim',
    lazy = false,
    dependencies = { 'mason-org/mason.nvim', 'neovim/nvim-lspconfig' },
    opts = { ensure_installed = servers, automatic_enable = true },
  },
  {
    'neovim/nvim-lspconfig',
    lazy = false,
    config = function()
      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = { globals = { 'vim' } },
            workspace = { library = vim.api.nvim_get_runtime_file('', true), checkThirdParty = false },
          },
        },
      })
      vim.lsp.enable('clangd') -- system clangd from pacman, not mason

      vim.diagnostic.config({ virtual_text = true, signs = true })

      -- Neovim's default gr*/gO maps would make `gr` wait for 'timeoutlen'.
      for _, lhs in ipairs({ 'grn', 'grr', 'gri', 'gra', 'grt', 'grx', 'gO' }) do
        pcall(vim.keymap.del, 'n', lhs)
      end
      pcall(vim.keymap.del, 'x', 'gra')

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('MyLspAttach', { clear = true }),
        callback = on_attach,
      })

      vim.api.nvim_create_user_command('Format', function() vim.lsp.buf.format() end, {})
      vim.api.nvim_create_user_command('OR', function()
        vim.lsp.buf.code_action({ context = { only = { 'source.organizeImports' }, diagnostics = {} }, apply = true })
      end, {})
      vim.api.nvim_create_user_command('Prettier', function()
        vim.cmd('write')
        vim.cmd('silent !npx prettier --write ' .. vim.fn.shellescape(vim.fn.expand('%:p')))
        vim.cmd('edit!')
      end, {})
    end,
  },
}
