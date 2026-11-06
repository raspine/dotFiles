local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')
local F = require('config.functions')

local function tmpdir()
  local d = vim.fn.tempname()
  vim.fn.mkdir(d, 'p')
  return d
end

T.test('cd_work ignores missing dir', function()
  local before = vim.fn.getcwd()
  vim.v.errmsg = ''
  F.cd_work('/nonexistent/xyz')
  T.eq(vim.fn.getcwd(), before)
  T.eq(vim.v.errmsg, '')
end)

T.test('cd_work changes to an existing dir', function()
  local d = tmpdir()
  F.cd_work(d)
  T.eq(vim.fn.resolve(vim.fn.getcwd()), vim.fn.resolve(d))
end)

T.test('InitWorkspace (\\ww) in a non-repo warns, not errors', function()
  vim.cmd('cd ' .. tmpdir())
  local got = {}
  local orig = vim.notify
  vim.notify = function(msg, level) table.insert(got, { msg, level }) end
  vim.v.errmsg = ''
  local ok, err = pcall(F.init_workspace)
  vim.notify = orig
  T.ok(ok, tostring(err))
  T.eq(vim.v.errmsg, '')
  T.eq(got[1], { 'Not a git repo', vim.log.levels.WARN })
end)

T.test('plain :cd does not run InitWorkspace', function()
  vim.cmd('enew')
  vim.cmd('badd ' .. vim.fn.tempname())
  local n = #vim.fn.getbufinfo({ buflisted = 1 })
  vim.cmd('cd ' .. tmpdir())
  T.eq(#vim.fn.getbufinfo({ buflisted = 1 }), n)
end)

for name, ft in pairs({ ['x.ino'] = 'c', ['x.tid'] = 'markdown', ['x.js.tid'] = 'javascript' }) do
  T.test(name .. ' is ' .. ft, function()
    vim.cmd('edit ' .. tmpdir() .. '/' .. name)
    T.eq(vim.bo.filetype, ft)
  end)
end

T.test('bin roundtrip keeps bytes', function()
  local path = tmpdir() .. '/x.bin'
  local bytes = '\0\1\2\255abc\n'
  local f = assert(io.open(path, 'wb')); f:write(bytes); f:close()
  vim.cmd('edit ' .. path)
  T.eq(vim.bo.filetype, 'xxd')
  T.ok(vim.fn.getline(1):find('^00000000:') ~= nil, 'buffer shows hex dump')
  vim.cmd('write')
  T.eq(vim.bo.modified, false)
  f = assert(io.open(path, 'rb')); local back = f:read('*a'); f:close()
  T.eq(back, bytes)
  vim.cmd('bwipeout!')
end)

T.test('delete_hidden_buffers wipes only hidden', function()
  vim.cmd('enew')
  local cur = vim.api.nvim_get_current_buf()
  local hidden = vim.fn.tempname()
  vim.cmd('badd ' .. hidden)
  F.delete_hidden_buffers()
  T.eq(vim.fn.bufexists(hidden), 0)
  T.ok(vim.api.nvim_buf_is_valid(cur))
end)

T.test('smart_save outside git writes file', function()
  local d = tmpdir()
  vim.cmd('cd ' .. d)
  local path = d .. '/s.txt'
  vim.cmd('edit ' .. path)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'hello' })
  F.smart_save()
  T.eq(vim.fn.readfile(path), { 'hello' })
end)

T.test('commands and vimscript wrappers exist', function()
  T.eq(vim.fn.exists(':DeleteBranch'), 2)
  T.eq(vim.fn.exists(':WipeReg'), 2)
  T.eq(vim.fn.exists(':Cd'), 0, ':Cd dropped')
  for _, fn in ipairs({ 'InitWorkspace', 'SmartSave', 'DeleteHiddenBuffers' }) do
    T.eq(vim.fn.exists('*' .. fn), 1, fn)
  end
end)

T.test('DeleteBranch callable from vimscript (\\gd map)', function()
  T.eq(vim.fn.exists('*DeleteBranch'), 1)
end)

T.test('wipe_reg clears registers but keeps e', function()
  vim.fn.setreg('a', 'x'); vim.fn.setreg('e', 'keep')
  F.wipe_reg()
  T.eq(vim.fn.getreg('a'), '')
  T.eq(vim.fn.getreg('e'), 'keep')
end)

T.done()
