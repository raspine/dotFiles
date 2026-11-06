-- Minimal headless test harness. Each test file:
--   local T = dofile(<dir>/helpers.lua); T.test(...); T.done()
local T = {}
local results = {}

T.dir = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h')

local function fmt(v)
  return type(v) == 'string' and string.format('%q', v) or vim.inspect(v)
end

function T.eq(actual, expected, msg)
  if not vim.deep_equal(actual, expected) then
    error((msg and (msg .. ': ') or '') .. 'expected ' .. fmt(expected) .. ', got ' .. fmt(actual), 2)
  end
end

function T.ok(cond, msg)
  if not cond then error(msg or 'expected truthy value', 2) end
end

function T.fixture(name)
  return T.dir .. '/fixtures/' .. name
end

function T.test(name, fn)
  local ok, err = pcall(fn)
  table.insert(results, { name = name, ok = ok, err = err })
end

function T.done()
  local failed = 0
  for _, r in ipairs(results) do
    if r.ok then
      io.stdout:write('PASS ' .. r.name .. '\n')
    else
      failed = failed + 1
      io.stdout:write('FAIL ' .. r.name .. ': ' .. tostring(r.err) .. '\n')
    end
  end
  io.stdout:flush()
  if failed == 0 then
    vim.cmd('qa!')
  else
    vim.cmd('cquit ' .. failed)
  end
end

return T
