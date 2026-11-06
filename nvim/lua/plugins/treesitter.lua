-- Treesitter highlighting and folds.
-- Languages without a parser (xc, openscad) keep their Vim syntax plugins.
local langs = {
  'c', 'cpp', 'python', 'javascript', 'typescript', 'tsx', 'json', 'lua', 'bash',
  'cmake', 'html', 'css', 'hcl', 'make', 'markdown', 'markdown_inline', 'vim',
  'vimdoc', 'gitcommit', 'diff',
}
vim.g.my_ts_langs = langs -- install.sh installs these headless

return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install(langs)

      local filetypes = {}
      for _, lang in ipairs(langs) do
        vim.list_extend(filetypes, vim.treesitter.language.get_filetypes(lang))
      end
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('MyTreesitter', { clear = true }),
        pattern = filetypes,
        callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
      })
    end,
  },
}
