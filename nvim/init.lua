-- Neovim config (terminal). See docs/superpowers/specs/2026-11-06-neovim-migration-design.md
vim.g.mapleader = '\\'
vim.g.maplocalleader = '\\'

require('config.options')
require('config.functions')
require('config.keymaps')
require('config.autocmds')

-- bootstrap lazy.nvim
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { 'Failed to clone lazy.nvim:\n' .. out, 'ErrorMsg' } }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  spec = { { import = 'plugins' } },
  change_detection = { enabled = false },
  install = { colorscheme = { 'habamax' } },
})
