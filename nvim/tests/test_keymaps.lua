local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

-- { mode, lhs, substring expected in the rhs (plain find) }
local cases = {
  { 'n', 'Q', '<Nop>' },
  { 'n', '<C-Z>', '<Nop>' },
  { 'n', '/', '/\\v' },
  { 'x', '/', '/\\v' },
  { 'n', '<F6>', 'AsyncStop' },
  { 'n', 'QF', 'Files' },
  { 'n', 'QB', 'Buffers' },
  { 'n', 'Q:', 'History:' },
  { 'n', 'S', '<Plug>Stamp' },
  { 'x', 'gS', '<Plug>VgSurround' }, -- same as gvim: surround wins
  { 'n', 'x', '<Plug>CamelCaseMotion_w' },
  { 'o', 'ix', '<Plug>CamelCaseMotion_iw' },
  { 'i', '<C-L>', '<Plug>CamelCaseMotion_w' },
  { 'x', '<C-C>', '"+y' },
  { 'i', '<C-V>', '"+P' },
  { 'c', '<C-V>', '<C-R>+' },
  { 'i', '<C-F>', 'gUiw' },
  { 'n', '<C-W>[', '<C-]>' },
  { 'n', '\\h', '^' },
  { 'n', '\\tl', 'tabnew' },
  { 'n', '\\gg', ':G<CR>' },
  { 'n', '\\ss', '%s/' },
  { 'n', '\\en', 'nvim/init.lua' },
  { 'n', '\\ev', '.vimrc' },
  { 'n', '\\bb', 'BreakpointSet' },
  { 'n', '\\ch', 'copen' },
  { 'n', '\\rg', ':Rg' },
  { 'n', '\\ek', 'FSSplitAbove' },
  { 'n', '\\ns', 'solarized' },
  { 'n', '<Space>', '<C-W>' },
  { 'n', '<Space>n', 'vnew' },
  { 'n', '<F11>', 'list!' },
}
for _, c in ipairs(cases) do
  T.test(c[1] .. ' ' .. c[2], function()
    local rhs = vim.fn.maparg(c[2], c[1])
    T.ok(rhs:find(c[3], 1, true) ~= nil, ('rhs %q lacks %q'):format(rhs, c[3]))
  end)
end

T.test('<C-s> calls smart_save', function()
  local m = vim.fn.maparg('<C-S>', 'n', false, true)
  T.ok(m.callback ~= nil or (m.rhs or ''):find('SmartSave') ~= nil)
end)

T.test('Y is the nvim default', function()
  T.eq(vim.fn.maparg('Y', 'n'), 'y$')
end)

T.test('w!! abbreviates to SudaWrite', function()
  T.ok(vim.fn.maparg('w!!', 'c', true):find('SudaWrite', 1, true) ~= nil)
end)

T.done()
