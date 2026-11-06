-- Ported from the .vimrc "key mappings" section (same keys, same modes).
-- LSP/completion/copilot maps live with their plugins (lua/plugins/*).
local F = require('config.functions')
local nxo = { 'n', 'x', 'o' } -- Vim's :map without select mode
local function map(mode, lhs, rhs, opts)
  vim.keymap.set(mode, lhs, rhs, opts or {})
end
local function rmap(mode, lhs, rhs, opts) -- recursive, like :map/:nmap
  map(mode, lhs, rhs, vim.tbl_extend('force', { remap = true }, opts or {}))
end

--{{{ general
map(nxo, '<C-z>', '<Nop>')   -- disable quick quit
map('n', 'Q', '<Nop>')       -- disable ex mode (gQ still works)
map({ 'n', 'x' }, '/', '/\\v')
map('n', '<F6>', ':AsyncStop<cr>')
-- (Y = y$ is the Neovim default)
--}}}

--{{{ fzf
map('n', 'Q:', ':History:<cr>')
map('n', 'Q/', ':History/<cr>')
map('n', 'QF', ':Files<cr>')
map('n', 'QG', ':GFiles<cr>')
map('n', 'QC', ':BCommits<cr>')
map('n', 'QL', ':Lines<cr>')
map('n', 'QB', ':Buffers<cr>')
map('n', 'QT', ':Tags<cr>')
map('n', 'QK', ':Helptags<cr>')
--}}}

--{{{ editing
vim.cmd('cnoreabbrev w!! SudaWrite') -- sudo can't prompt inside Neovim
rmap('i', '<C-F>', '<Esc>gUiw`]a')   -- uppercase the word just typed
map('n', '<F11>', ':set list!<CR>')

-- 'S' = repeatable "stamp" (replace word with last yank); 'cc' replaces S.
map('n', '<Plug>Stamp', 'diw"0P:call repeat#set("\\<Plug>Stamp")<CR>', { silent = true })
rmap('n', 'S', '<Plug>Stamp')
-- (.vimrc's `xmap gS "0P` is overridden by vim-surround in gvim too; kept that way)

-- 'x'/'X' = CamelCase/snake_case-aware w/b (use dl/dh instead of x/X).
rmap(nxo, 'x', '<Plug>CamelCaseMotion_w', { silent = true })
rmap(nxo, 'X', '<Plug>CamelCaseMotion_b', { silent = true })
rmap({ 'o', 'x' }, 'ix', '<Plug>CamelCaseMotion_iw', { silent = true })
rmap({ 'o', 'x' }, 'iX', '<Plug>CamelCaseMotion_ib', { silent = true })
rmap('i', '<C-l>', '<C-o><Plug>CamelCaseMotion_w', { silent = true })
rmap('i', '<C-h>', '<C-o><Plug>CamelCaseMotion_b', { silent = true })

-- system clipboard, classic style
rmap('x', '<C-c>', '"+y')
rmap('x', '<C-x>', '"+c')
rmap('x', '<C-v>', 'c<ESC>"+p=\']')
rmap('i', '<C-v>', '<C-o>"+P<C-o>=\']')
rmap('c', '<C-v>', '<C-R>+')

map('n', '<c-w>[', '<c-w>v<c-]>') -- ctags in vertical split
--}}}

--{{{ leader
rmap(nxo, '<leader>h', '^')
rmap(nxo, '<leader>j', '%')
rmap(nxo, '<leader>l', '$')
map('n', '<leader>x', 'V`]') -- reselect pasted text

map('n', '<leader>tl', ':tabnew<cr>')
map('n', '<leader>t<space>', ':tabclose<cr>')

map('n', '<leader>rr', ':reg<CR>:put<space>')
map('n', '<leader>r<space>', F.wipe_reg)
map('n', '<leader>rg', ':Rg <c-r>=expand("<cword>")<cr>')

map('n', '<leader>vv', ':find<space>')
map('n', '<leader>vh', ':vert topleft sfind<space>')
map('n', '<leader>vl', ':vert sfind<space>')
map('n', '<leader>vk', ':sfind<space>')
map('n', '<leader>vj', ':rightbelow sfind<space>')
map('n', '<leader>vd', ':bp<bar>sp<bar>bn<bar>bd<CR>')
map('n', '<leader>v<space>', F.delete_hidden_buffers)

map('n', '<leader>ww', F.init_workspace)
map('c', '<leader>w<space>', 'visual<cr>') -- exit ex mode

-- config files
local function edit_split(path) return '<C-w><C-v><C-l>:e ' .. path .. '<cr>' end
map('n', '<leader>en', edit_split('~/dotFiles/nvim/init.lua'))
map('n', '<leader>ev', edit_split('~/dotFiles/.vimrc'))
map('n', '<leader>eb', edit_split('~/dotFiles/.bashrc'))
map('n', '<leader>es', edit_split('~/dotFiles/.sshrc'))
map('n', '<leader>ea', edit_split('~/.config/awesome/rc.lua'))
map('n', '<leader>eg', edit_split('~/.gitconfig'))
map('n', '<leader>ec', edit_split('~/dotFiles/ftplugin/cpp.vim'))
map('n', '<leader>ex', edit_split('~/dotFiles/ftplugin/xc.vim'))
map('n', '<leader>et', edit_split('~/dotFiles/ftplugin/typescript.vim'))
map('n', '<leader>ep', edit_split('~/dotFiles/ftplugin/python.vim'))
map('n', '<leader>q', '<esc>:w<cr>:so %<cr>')
-- c/c++ companion file (vim-fswitch)
map('n', '<leader>ek', ':FSSplitAbove<cr>')
map('n', '<leader>ej', ':FSSplitBelow<cr>')
map('n', '<leader>eh', ':FSSplitLeft<cr>')
map('n', '<leader>el', ':FSSplitRight<cr>')
map('n', '<leader>ee', ':FSHere<cr>')

-- quickfix (<leader>cc / <leader>cm reserved for ftplugins)
map('n', '<leader>ch', ':vert topleft copen<cr>')
map('n', '<leader>cj', ':botright copen<cr>')
map('n', '<leader>ck', ':topleft copen<cr>')
map('n', '<leader>cl', ':vert botright copen<cr>')
map('n', '<leader>c<space>', ':cclose<cr>')

-- preview
map('n', '<leader>pp', ':ptag<cr>')
map('n', '<leader>p<space>', ':pclose<cr>')

-- breakpoints (vim-breakgutter)
map('n', '<leader>bb', ':BreakpointSet<cr>')
map('n', '<leader>bc', ':BreakpointClear<cr>')
map('n', '<leader>b<space>', ':BreakpointClearAll<cr>')

-- git
map('n', '<leader>gg', ':G<cr>')
map('n', '<leader>gh', ':Gvdiff HEAD<cr>')
map('n', '<leader>gv', ':tab Gvdiffsplit<cr>')
map('n', '<leader>gs', ':tab Ghdiffsplit<cr>')
map('n', '<leader>g<space>', ':windo diffoff<cr>:q<cr>:Gedit<cr>')
map('n', '<leader>gd', ":Git branch<cr>:call DeleteBranch('')<left><left>")
map('n', '<leader>gb', ':Git branch<cr>:Git checkout<space>')
map('n', '<leader>gB', ':Git branch -a<cr>:Git checkout<space>')
map('n', '<leader>gy', ':exec "!urxvt -e /bin/bash /home/jsc/work/monorepo/tools/workflow/scripts/wf-start.sh&"<cr>')

-- location list
map('n', '<leader>zz', ':lopen<cr>')
map('n', '<leader>z/', ':lvim /<c-r>=expand("<cword>")<cr>/ %<cr>:lopen<cr>')
map('n', '<leader>z<space>', ':lclose<cr>')

-- search and replace helpers
map('n', '<leader>ss', ':%s/\\<<c-r>=expand("<cword>")<cr>\\>/')
map('n', '<leader>s<space>', ':windo %s/<c-r>=expand("<cword>")<cr>/')

-- colors
map('n', '<leader>ns', ':colorscheme solarized<cr>:set background=light<cr>')
map('n', '<leader>nm', ':colorscheme hybrid_material<cr>:set background=dark<cr>')
--}}}

--{{{ save
map({ 'n', 'o' }, '<C-s>', F.smart_save)
map('x', '<C-s>', function()
  vim.cmd('normal! \27') -- leave visual mode
  F.smart_save()
end)
map('i', '<C-s>', '<C-o><cmd>lua require("config.functions").smart_save()<cr>')
--}}}

--{{{ windows
map('n', '<space>', '<c-w>')
map('n', '<space>9', '100<C-w>|')
map('n', '<space>n', ':vnew<cr>')
--}}}
