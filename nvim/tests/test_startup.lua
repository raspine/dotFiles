local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

T.test('leader is backslash', function() T.eq(vim.g.mapleader, '\\') end)
T.test('lazy is loaded', function() T.ok(package.loaded['lazy'] ~= nil) end)
T.test('no startup error', function() T.eq(vim.v.errmsg, '') end)

T.done()
