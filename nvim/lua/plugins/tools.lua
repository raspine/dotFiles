-- Build/run/search tools.
return {
  { 'skywind3000/asyncrun.vim', lazy = false },
  {
    'vim-test/vim-test',
    lazy = false,
    init = function() vim.g['test#strategy'] = 'asyncrun' end,
  },
  {
    'junegunn/fzf.vim',
    lazy = false,
    dependencies = { 'junegunn/fzf' }, -- vim plugin part; binary comes from pacman
    config = function()
      vim.cmd([[
        command! -bang -nargs=? -complete=dir Files
                    \ call fzf#vim#files(<q-args>, fzf#vim#with_preview(), <bang>0)
        command! -bang Colors
          \ call fzf#vim#colors({'left': '15%', 'options': '--reverse --margin 30%,0'}, <bang>0)
        command! -bang -nargs=* Rg
                    \ call fzf#vim#grep(
                    \   'rg --column --line-number --no-heading --color=always --no-ignore-vcs '.shellescape(<q-args>), 1,
                    \   <bang>0 ? fzf#vim#with_preview('up:60%')
                    \           : fzf#vim#with_preview('right:50%:hidden', '?'),
                    \   <bang>0)
        command! -bang -nargs=* Ra
                    \ call fzf#vim#grep(
                    \   'rg --column --line-number --no-heading --color=always '.shellescape(<q-args>), 1,
                    \   <bang>0 ? fzf#vim#with_preview('up:60%')
                    \           : fzf#vim#with_preview('right:50%:hidden', '?'),
                    \   <bang>0)
      ]])
    end,
  },
}
