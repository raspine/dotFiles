local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

local function edit(name)
  vim.v.errmsg = ''
  vim.cmd('edit ' .. vim.fn.fnameescape(T.fixture(name)))
  return vim.api.nvim_get_current_buf()
end

local function attach(name, client)
  local buf = edit(name)
  local ok = vim.wait(30000, function()
    return #vim.lsp.get_clients({ bufnr = buf, name = client }) > 0
  end, 200)
  T.ok(ok, client .. ' did not attach to ' .. name)
  return buf
end

for _, c in ipairs({
  { 'sample.cpp', 'clangd' },
  { 'sample.ts', 'ts_ls' },
  { 'sample.py', 'basedpyright' },
  { 'sample.lua', 'lua_ls' },
  { 'sample.sh', 'bashls' },
  { 'sample.json', 'jsonls' },
  { 'CMakeLists.txt', 'neocmake' },
}) do
  T.test(c[2] .. ' attaches to ' .. c[1], function() attach(c[1], c[2]) end)
end

T.test('LspAttach maps in lua buffer', function()
  attach('sample.lua', 'lua_ls')
  for _, lhs in ipairs({ 'gd', 'gy', 'gr', 'K', '[g', ']g', '\\rn', '\\a', '\\ac', '\\qf', '\\o', '\\O', '<Tab>' }) do
    local m = vim.fn.maparg(lhs, 'n', false, true)
    T.eq(m.buffer, 1, 'buffer-local n ' .. lhs)
  end
  T.ok(vim.fn.maparg('\\f', 'n', false, true).buffer ~= 1, 'LSP <leader>f dropped')
  for _, lhs in ipairs({ '\\a', '<Tab>', '<S-Tab>' }) do
    T.eq(vim.fn.maparg(lhs, 'x', false, true).buffer, 1, 'buffer-local x ' .. lhs)
  end
end)

T.test('<leader>qf lets nvim fill in cursor diagnostics', function()
  attach('sample.lua', 'lua_ls')
  local captured
  local orig = vim.lsp.buf.code_action
  vim.lsp.buf.code_action = function(opts) captured = opts end
  vim.fn.maparg('\\qf', 'n', false, true).callback()
  vim.lsp.buf.code_action = orig
  T.eq(captured.context.only, { 'quickfix' })
  T.eq(captured.context.diagnostics, nil, 'diagnostics={} hides the cursor diagnostics from the server')
end)

T.test('default gr* maps removed', function()
  for _, lhs in ipairs({ 'grn', 'grr', 'gri', 'gra', 'grt', 'gO' }) do
    T.eq(vim.fn.maparg(lhs, 'n'), '', lhs)
  end
end)

T.test('cpp keeps MyClangFormat on <leader>f', function()
  attach('sample.cpp', 'clangd')
  T.ok(vim.fn.maparg('\\f', 'n'):find('MyClangFormat', 1, true) ~= nil, vim.fn.maparg('\\f', 'n'))
end)

T.test('commands Format OR Prettier', function()
  for _, c in ipairs({ 'Format', 'OR', 'Prettier' }) do
    T.eq(vim.fn.exists(':' .. c), 2, c)
  end
end)

T.test('xc gets no client and no error', function()
  local buf = edit('sample.xc')
  vim.wait(1000)
  T.eq(#vim.lsp.get_clients({ bufnr = buf }), 0)
  T.eq(vim.v.errmsg, '')
end)

T.test('diagnostics show virtual text', function()
  T.ok(vim.diagnostic.config().virtual_text, 'virtual_text off')
end)

T.done()
