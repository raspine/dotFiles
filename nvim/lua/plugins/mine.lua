-- My own plugins (plain Vimscript, no Vim-only APIs).
local names = { 'target', 'testdog', 'breakgutter', 'git-project', 'code-runner', 'xc', 'smart-idf-button', 'fswitch' }
local specs = {}
for _, n in ipairs(names) do
  table.insert(specs, { 'raspine/vim-' .. n, lazy = false })
end
return specs
