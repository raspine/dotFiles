-- Statusline pieces for lualine, mirroring the old airline layout.
local M = {}

-- CMake build info from cpp.vim's CMakeStat() (empty until a C++ file loaded it).
function M.cmake()
  if vim.fn.exists('*CMakeStat') == 1 then
    return vim.fn.CMakeStat()
  end
  return ''
end

-- '$' while vim-obsession is recording a session.
function M.obsession()
  if vim.fn.exists('*ObsessionStatus') == 1 then
    return vim.fn.ObsessionStatus('$', '')
  end
  return ''
end

-- Only show encoding/format when they differ from utf-8/unix
-- (was airline's ffenc skip_expected_string).
function M.show_encoding()
  local enc = vim.bo.fileencoding ~= '' and vim.bo.fileencoding or vim.o.encoding
  return enc ~= 'utf-8'
end

function M.show_fileformat()
  return vim.bo.fileformat ~= 'unix'
end

-- Branch name limited to 20 chars (was displayed_head_limit = 20).
function M.branch_fmt(s)
  return s:sub(1, 20)
end

return M
