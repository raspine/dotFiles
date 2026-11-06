-- Ports of the helper functions from .vimrc ("various scripts" section).
local M = {}

-- cd into dir if it exists (e.g. ~/work is missing on some machines).
function M.cd_work(dir)
  local path = vim.fn.expand(dir)
  if vim.fn.isdirectory(path) == 1 then
    vim.cmd.cd(vim.fn.fnameescape(path))
  end
end

-- Set 'path', build ctags and open the project's main/test files.
-- Relies on raspine/vim-git-project (GP_*), vim-obsession and fugitive.
function M.init_workspace()
  if vim.fn.exists('*GP_is_repo') == 0 or vim.fn.GP_is_repo() == 0 then
    vim.notify('Not a git repo', vim.log.levels.WARN)
    return
  end

  vim.o.path = '.,' .. vim.fn.GP_get_vim_dirs() .. 'import/**'
  vim.cmd('silent! !ctags -R -f .tags')

  -- Stop obsession so the current session isn't overwritten by the new project.
  if vim.fn.exists('*ObsessionStatus') == 1 and vim.fn.ObsessionStatus() == '[$]' then
    vim.cmd('Obsession')
  end

  vim.cmd('silent! bufdo bd')

  local function open(cmd, file)
    vim.cmd(cmd .. ' ' .. vim.fn.fnameescape(file))
    vim.fn.FugitiveDetect(vim.fn.getcwd())
    vim.cmd('filetype detect')
  end

  -- Files containing the repo root name: *test* files first, others split.
  local files = vim.fn.GP_get_files(vim.fn.GP_get_root_name())
  for _, f in ipairs(files) do
    if f:find('test', 1, true) then open('edit', f) end
  end
  for _, f in ipairs(files) do
    if not f:find('test', 1, true) then open('split', f) end
  end

  vim.cmd('silent! 3 wincmd j')
end

-- :Gwrite inside a git repo (stages the file), :update otherwise; then
-- append the file's tags to .tags if present.
function M.smart_save()
  local in_git = vim.fn.exists(':Gwrite') == 2
    and vim.fn.exists('*FugitiveGitDir') == 1
    and vim.fn.FugitiveGitDir() ~= ''
  vim.cmd(in_git and 'Gwrite' or 'update')

  if vim.fn.filereadable('.tags') == 1 then
    vim.fn.system({ 'ctags', '-f', '.tags', '-a', vim.fn.expand('%') })
  end
end

-- Wipe every buffer not shown in any window of any tab.
function M.delete_hidden_buffers()
  local visible = {}
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
      visible[vim.api.nvim_win_get_buf(win)] = true
    end
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if not visible[buf] and vim.fn.bufexists(buf) == 1 then
      vim.cmd('silent! bwipeout ' .. buf)
    end
  end
end

-- Delete a branch locally and on origin.
function M.delete_branch(branch)
  vim.cmd('Git branch -D ' .. branch)
  vim.cmd('Git push origin :' .. branch)
end

-- Clear registers, except e.
function M.wipe_reg()
  for r in ('123456789abcdfghijklmnopqrstuvwxz/-"'):gmatch('.') do
    vim.fn.setreg(r, '')
  end
end

vim.api.nvim_create_user_command('DeleteBranch', function(o) M.delete_branch(o.args) end, { nargs = 1 })
vim.api.nvim_create_user_command('WipeReg', M.wipe_reg, {})
-- Replaces the cd-hook plugin: :Cd {dir} changes directory and sets up the
-- workspace. Plain :cd is left alone (InitWorkspace wipes buffers).
vim.api.nvim_create_user_command('Cd', function(o)
  vim.cmd.cd(vim.fn.fnameescape(o.args))
  M.init_workspace()
end, { nargs = 1, complete = 'dir' })

-- Vimscript-callable names, so `:call InitWorkspace()` habits keep working.
vim.cmd([[
function! InitWorkspace() abort
  lua require('config.functions').init_workspace()
endfunction
function! SmartSave() abort
  lua require('config.functions').smart_save()
endfunction
function! DeleteHiddenBuffers() abort
  lua require('config.functions').delete_hidden_buffers()
endfunction
function! DeleteBranch(branch) abort
  call v:lua.require('config.functions').delete_branch(a:branch)
endfunction
]])

return M
