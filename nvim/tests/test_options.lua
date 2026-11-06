local T = dofile(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h') .. '/helpers.lua')

local expected = {
  swapfile = false, modeline = true, modelines = 5, showmode = true,
  showcmd = true, hidden = true, showmatch = true, cursorline = true,
  number = true, relativenumber = true, undofile = true, splitright = true,
  formatoptions = 'qrn1', fixendofline = false, errorbells = false,
  visualbell = true, joinspaces = false, mouse = 'a',
  wildmode = 'list:longest', wildignorecase = false, fileignorecase = false,
  ignorecase = true, smartcase = true, hlsearch = true, wrap = false,
  textwidth = 79, colorcolumn = '85', backup = false, writebackup = false,
  cmdheight = 2, updatetime = 300, signcolumn = 'yes',
  listchars = 'eol:¬,tab:>·,trail:~,extends:>,precedes:<,space:.',
  termguicolors = true,
}

for name, value in pairs(expected) do
  T.test('option ' .. name, function() T.eq(vim.go[name], value, name) end)
end

T.test('tags contains .tags', function()
  T.ok(vim.tbl_contains(vim.opt.tags:get(), '.tags'), vim.o.tags)
end)

T.test('shortmess contains c', function()
  T.ok(vim.o.shortmess:find('c', 1, true) ~= nil, vim.o.shortmess)
end)

T.done()
