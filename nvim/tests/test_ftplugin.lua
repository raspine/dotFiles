local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

local function edit(name)
  vim.v.errmsg = ''
  vim.cmd('silent! %bwipeout!')
  vim.cmd('edit ' .. vim.fn.fnameescape(T.fixture(name)))
end

T.test('cpp loads cleanly', function()
  edit('sample.cpp')
  T.eq(vim.v.errmsg, '')
  T.eq(vim.bo.filetype, 'cpp')
  T.eq(vim.fn.exists('*CMakeStat'), 1, 'CMakeStat defined')
  T.eq(vim.wo.foldmethod, 'expr')
  T.eq(vim.bo.expandtab, true)
  T.ok(vim.fn.maparg('<F5>', 'n') ~= '', '<F5> mapped')
end)

T.test('c uses treesitter fold expr and noexpandtab', function()
  edit('sample.c')
  T.eq(vim.v.errmsg, '')
  T.eq(vim.wo.foldmethod, 'expr')
  T.eq(vim.bo.expandtab, false)
end)

T.test('sh settings stay local', function()
  edit('sample.sh')
  T.eq(vim.bo.shiftwidth, 2)
  T.eq(vim.wo.foldmethod, 'marker')
  vim.cmd('enew')
  T.eq(vim.bo.shiftwidth, 8, 'shiftwidth leaked to new buffer')
  T.eq(vim.wo.foldmethod, 'manual', 'foldmethod leaked to new buffer')
end)

T.test('ts loads without coc Prettier', function()
  edit('sample.ts')
  T.eq(vim.v.errmsg, '')
  T.eq(vim.bo.shiftwidth, 4)
end)

T.test('js loads without coc Prettier', function()
  edit('sample.js')
  T.eq(vim.v.errmsg, '')
end)

T.test('xc loads', function()
  edit('sample.xc')
  T.eq(vim.v.errmsg, '')
  T.eq(vim.bo.filetype, 'xc')
end)

T.done()
