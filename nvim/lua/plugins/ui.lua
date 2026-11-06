-- Colorschemes and statusline (lualine, laid out like the old airline).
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
  {
    'altercation/vim-colors-solarized',
    lazy = false,
    init = function() vim.g.solarized_menu = 0 end, -- no GUI menus in terminal nvim
  },
  {
    'nvim-lualine/lualine.nvim',
    lazy = false,
    config = function()
      local S = require('config.statusline')
      require('lualine').setup({
        options = { theme = 'auto' },
        sections = {
          lualine_a = { { 'branch', fmt = S.branch_fmt } },
          lualine_b = { S.cmake },
          lualine_c = { 'filename' },
          lualine_x = {
            { 'encoding', cond = S.show_encoding },
            { 'fileformat', cond = S.show_fileformat },
            'filetype',
          },
          lualine_y = {},
          lualine_z = { S.obsession, 'progress', 'location' },
        },
        tabline = { lualine_a = { { 'buffers', mode = 0, path = 0 } } },
      })
    end,
  },
}
