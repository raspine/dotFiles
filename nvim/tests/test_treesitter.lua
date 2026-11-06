local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

local function edit(name)
  vim.v.errmsg = ''
  vim.cmd('silent! %bwipeout!')
  vim.cmd('edit ' .. vim.fn.fnameescape(T.fixture(name)))
  return vim.api.nvim_get_current_buf()
end

for _, name in ipairs({ 'sample.c', 'sample.cpp', 'sample.py', 'sample.lua', 'sample.ts',
  'sample.js', 'sample.sh', 'sample.json', 'CMakeLists.txt', 'sample.md' }) do
  T.test('treesitter highlights ' .. name, function()
    local buf = edit(name)
    T.ok(vim.treesitter.highlighter.active[buf] ~= nil, 'no active highlighter for ' .. vim.bo.filetype)
    T.eq(vim.v.errmsg, '')
  end)
end

T.test('xc keeps vim syntax', function()
  local buf = edit('sample.xc')
  T.eq(vim.treesitter.highlighter.active[buf], nil)
  T.eq(vim.bo.syntax, 'xc')
end)

T.test('function textobjects dropped', function()
  T.eq(vim.fn.maparg('af', 'o'), '')
  T.eq(vim.fn.maparg('if', 'x'), '')
end)

T.test('cpp folds come from treesitter', function()
  edit('sample.cpp')
  T.eq(vim.wo.foldmethod, 'expr')
  T.ok(vim.fn.foldlevel(5) > 0, 'line inside add() should be in a fold')
end)

T.done()
