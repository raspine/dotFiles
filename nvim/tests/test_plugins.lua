local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

for _, c in ipairs({ 'G', 'Obsession', 'AsyncRun', 'AsyncStop', 'Files', 'Rg', 'Ra',
  'Colors', 'TestNearest', 'TableModeToggle', 'SudaWrite', 'FSHere', 'BreakpointSet', 'Abolish' }) do
  T.test('command :' .. c, function() T.eq(vim.fn.exists(':' .. c), 2, c) end)
end

for _, f in ipairs({ 'FindExeTarget', 'GP_is_repo', 'ObsessionStatus', 'TestCaseArg', 'GetGdbBreakpointArgs' }) do
  T.test('function ' .. f, function() T.eq(vim.fn.exists('*' .. f), 1, f) end)
end

T.test('colorscheme hybrid_material', function() T.eq(vim.g.colors_name, 'hybrid_material') end)
T.test('background dark', function() T.eq(vim.o.background, 'dark') end)
T.test('no coc', function() T.eq(vim.fn.exists(':CocInfo'), 0) end)
T.test('Rg uses --no-ignore-vcs', function()
  T.ok(vim.api.nvim_get_commands({})['Rg'].definition:find('no%-ignore%-vcs') ~= nil)
end)
T.test('no startup error', function() T.eq(vim.v.errmsg, '') end)

T.done()
