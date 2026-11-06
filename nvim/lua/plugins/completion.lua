-- blink.cmp completion (replaces coc's completion menu).
-- <Tab>: accept Copilot suggestion > next menu item > literal tab.
local function copilot_accept()
  local ok, suggestion = pcall(require, 'copilot.suggestion')
  if ok and suggestion.is_visible() then
    suggestion.accept()
    return true
  end
end

return {
  {
    'saghen/blink.cmp',
    version = '1.*',
    lazy = false,
    opts = {
      -- off in the CopilotChat buffer. In markdown blink stays enabled (its
      -- <Tab> accepts Copilot) but has no sources, so no menu — as in gvim,
      -- where b:coc_suggest_disable turned off coc but kept Copilot.
      enabled = function() return vim.bo.filetype ~= 'copilot-chat' end,
      keymap = {
        preset = 'none',
        ['<Tab>'] = { copilot_accept, 'select_next', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'fallback' },
        ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        ['<CR>'] = { 'accept', 'fallback' },
        ['<C-e>'] = { 'hide', 'fallback' },
        ['<C-n>'] = { 'select_next', 'fallback' },
        ['<C-p>'] = { 'select_prev', 'fallback' },
      },
      completion = {
        list = { selection = { preselect = true, auto_insert = false } },
        documentation = { auto_show = true },
      },
      signature = { enabled = true },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        per_filetype = { markdown = {} },
      },
    },
  },
}
