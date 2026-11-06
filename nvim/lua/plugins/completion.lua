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
      -- off in markdown and the CopilotChat buffer (was b:coc_suggest_disable)
      enabled = function()
        return not vim.tbl_contains({ 'markdown', 'copilot-chat' }, vim.bo.filetype)
      end,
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
      sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
    },
  },
}
