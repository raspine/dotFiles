-- Colorschemes (lualine added in a later task).
return {
  {
    'kristijanhusak/vim-hybrid-material',
    lazy = false,
    priority = 1000,
    config = function()
      vim.o.background = 'dark'
      vim.cmd.colorscheme('hybrid_material')
    end,
  },
  { 'altercation/vim-colors-solarized', lazy = false },
}
