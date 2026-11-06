-- Ported from the .vimrc "auto commands" section.
local F = require('config.functions')

vim.filetype.add({
  extension = { tid = 'markdown', ino = 'c' },
  pattern = { ['.*%.js%.tid'] = { 'javascript', { priority = 10 } } },
})

local group = vim.api.nvim_create_augroup('MyAutoCommands', { clear = true })

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  callback = function() F.cd_work('~/work') end,
})

vim.api.nvim_create_autocmd('QuickFixCmdPost', {
  group = group,
  pattern = '*',
  callback = function() pcall(vim.fn['asyncrun#quickfix_toggle'], 8, 1) end,
})

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'fugitive',
  callback = function(ev)
    vim.keymap.set('n', 'q', ':q<cr>:wincmd p<cr>', { buffer = ev.buf, silent = true })
  end,
})

-- Hex editing of *.bin files through xxd.
local bin = vim.api.nvim_create_augroup('Binary', { clear = true })
vim.api.nvim_create_autocmd('BufReadPre', {
  group = bin, pattern = '*.bin',
  callback = function() vim.bo.binary = true end,
})
vim.api.nvim_create_autocmd('BufReadPost', {
  group = bin, pattern = '*.bin',
  callback = function()
    if vim.bo.binary then
      vim.cmd('silent %!xxd')
      vim.bo.filetype = 'xxd'
    end
  end,
})
vim.api.nvim_create_autocmd('BufWritePre', {
  group = bin, pattern = '*.bin',
  callback = function()
    if vim.bo.binary then vim.cmd('silent %!xxd -r') end
  end,
})
vim.api.nvim_create_autocmd('BufWritePost', {
  group = bin, pattern = '*.bin',
  callback = function()
    if vim.bo.binary then
      vim.cmd('silent %!xxd')
      vim.bo.modified = false
    end
  end,
})
