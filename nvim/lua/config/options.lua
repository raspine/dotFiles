-- Ported from .vimrc sections: general, wild mode, searching, line wrapping,
-- and the coc-related options. Dropped (Neovim defaults / GUI-only):
-- nocompatible, ttyfast, encoding, t_SI/t_SR/t_EI, guioptions, guifont,
-- printfont, printoptions, vim-sensible.
local o = vim.opt

-- general
o.swapfile = false
o.modeline = true
o.modelines = 5
o.showmode = true
o.showcmd = true
o.hidden = true
o.showmatch = true
o.cursorline = true
o.relativenumber = true
o.number = true
o.undofile = true
o.splitright = true
o.formatoptions = 'qrn1'
o.fixendofline = false
o.errorbells = false
o.visualbell = true
o.joinspaces = false
o.tags:append('.tags')
o.mouse = 'a'
o.termguicolors = true
o.listchars = 'eol:¬,tab:>·,trail:~,extends:>,precedes:<,space:.'

-- wild mode
o.wildmode = 'list:longest'
o.wildignorecase = false
o.fileignorecase = false

-- searching
o.ignorecase = true
o.smartcase = true
o.hlsearch = true

-- line wrapping
o.wrap = false
o.textwidth = 79
o.colorcolumn = '85'

-- LSP friendliness (was the coc section)
o.backup = false
o.writebackup = false
o.cmdheight = 2
o.updatetime = 300
o.shortmess:append('c')
o.signcolumn = 'yes'
