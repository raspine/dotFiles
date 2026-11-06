local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

-- blink installs its insert maps per buffer on InsertEnter, once its async
-- setup is done; wait for that so the tests go through blink's keymap.
local function blink_owns_tab()
  return vim.wait(15000, function()
    vim.api.nvim_exec_autocmds('InsertEnter', { buffer = 0 })
    return (vim.fn.maparg('<Tab>', 'i', false, true).desc or ''):find('blink', 1, true) ~= nil
  end, 200)
end

local function type_in_new_buffer(keys, opts)
  vim.cmd('enew!')
  for k, v in pairs(opts) do vim.bo[k] = v end
  T.ok(blink_owns_tab(), 'blink did not map <Tab> in insert mode')
  vim.api.nvim_feedkeys(vim.keycode(keys), 'xt', false)
  return vim.api.nvim_buf_get_lines(0, 0, -1, false)
end

T.test('<Tab> inserts a literal tab without menu/suggestion', function()
  local lines = type_in_new_buffer('i<Tab>x<Esc>', { expandtab = false })
  T.eq(lines, { '\tx' })
end)

T.test('<Tab> inserts spaces with expandtab', function()
  local lines = type_in_new_buffer('i<Tab>x<Esc>', { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 })
  T.eq(lines, { '    x' })
end)

T.test('<CR> without menu inserts a newline', function()
  local lines = type_in_new_buffer('ia<CR>b<Esc>', {})
  T.eq(lines, { 'a', 'b' })
end)

T.test('blink is the completion engine', function()
  T.ok(pcall(require, 'blink.cmp'), 'blink.cmp not loadable')
end)

T.test('completion disabled in copilot-chat and prompt buffers, enabled in lua', function()
  local enabled = require('blink.cmp.config').enabled
  vim.cmd('enew'); vim.bo.filetype = 'copilot-chat'
  T.eq(enabled(), false, 'copilot-chat')
  vim.cmd('enew'); vim.bo.buftype = 'prompt'
  T.eq(enabled(), false, 'prompt')
  vim.cmd('edit ' .. T.fixture('sample.lua'))
  T.eq(enabled(), true, 'lua')
end)

T.test('<leader>cp opens CopilotChat', function()
  T.ok(vim.fn.maparg('\\cp', 'n'):find('CopilotChatOpen', 1, true) ~= nil, vim.fn.maparg('\\cp', 'n'))
  T.eq(vim.fn.exists(':CopilotChatOpen'), 2)
end)

T.test('copilot.lua suggestion module available', function()
  T.ok(pcall(require, 'copilot.suggestion'), 'copilot.suggestion not loadable')
end)

T.test('copilot enabled for markdown and yaml', function()
  require('copilot') -- lazy-loaded on InsertEnter
  local ft = require('copilot.config').filetypes
  T.eq(ft.markdown, true)
  T.eq(ft.yaml, true)
end)

T.test('markdown: no completion menu sources but blink <Tab> mapped for copilot', function()
  vim.cmd('edit ' .. T.fixture('sample.md'))
  T.ok(blink_owns_tab(), 'no blink <Tab> in markdown, copilot suggestions cannot be accepted')
  T.eq(require('blink.cmp.config').sources.per_filetype.markdown, {})
end)

T.test('no errors', function() T.eq(vim.v.errmsg, '') end)

T.done()
