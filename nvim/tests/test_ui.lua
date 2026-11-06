local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

T.test('lualine loaded with buffer tabline', function()
  T.ok(package.loaded['lualine'] ~= nil, 'lualine not loaded')
  T.eq(vim.o.showtabline, 2)
end)

T.test('cmake segment empty in a plain buffer', function()
  vim.cmd('enew')
  T.eq(require('config.statusline').cmake(), '')
end)

T.test('cmake segment uses CMakeStat after a cpp file', function()
  vim.cmd('edit ' .. T.fixture('sample.cpp'))
  local s = require('config.statusline').cmake()
  T.eq(type(s), 'string')
  T.eq(vim.v.errmsg, '')
end)

T.test('obsession segment empty without a session', function()
  T.eq(require('config.statusline').obsession(), '')
end)

T.test('encoding/fileformat hidden for utf-8/unix', function()
  local S = require('config.statusline')
  vim.cmd('enew')
  T.eq(S.show_encoding(), false)
  T.eq(S.show_fileformat(), false)
  vim.bo.fileformat = 'dos'
  T.eq(S.show_fileformat(), true)
end)

T.test('branch truncated to 20 chars', function()
  T.eq(require('config.statusline').branch_fmt(string.rep('b', 30)), string.rep('b', 20))
end)

T.test('<leader>ns / <leader>nm switch colors', function()
  vim.cmd('normal \\ns')
  T.eq(vim.g.colors_name, 'solarized')
  T.eq(vim.o.background, 'light')
  vim.cmd('normal \\nm')
  T.eq(vim.g.colors_name, 'hybrid_material')
  T.eq(vim.o.background, 'dark')
  -- solarized.vim runs `silent! aunmenu Solarized` on every load: invisible, but sets v:errmsg
  T.eq(vim.v.errmsg:gsub('^E329: No menu "Solarized"$', ''), '')
end)

T.done()
