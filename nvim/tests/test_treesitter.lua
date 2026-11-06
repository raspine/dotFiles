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

T.test('function textobject maps', function()
  T.ok(vim.fn.maparg('af', 'o') ~= '', 'o af')
  T.ok(vim.fn.maparg('if', 'x') ~= '', 'x if')
end)

T.test('daf deletes the lua function', function()
  edit('sample.lua')
  local before = vim.api.nvim_buf_line_count(0)
  vim.api.nvim_win_set_cursor(0, { 4, 2 }) -- inside M.add
  vim.cmd('normal daf')
  T.eq(vim.api.nvim_buf_line_count(0), before - 3) -- charwise: 4 lines collapse to 1 empty line
  T.ok(not table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n'):find('M.add'), 'function still present')
  vim.cmd('edit!')
end)

T.test('cpp folds come from treesitter', function()
  edit('sample.cpp')
  T.eq(vim.wo.foldmethod, 'expr')
  T.ok(vim.fn.foldlevel(5) > 0, 'line inside add() should be in a fold')
end)

T.done()
