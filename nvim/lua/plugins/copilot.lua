-- Copilot inline suggestions (accepted with <Tab>, see completion.lua)
-- and Copilot Chat (<leader>cp). Needs Node >= 22 (nvm default: lts).
return {
  {
    'zbirenbaum/copilot.lua',
    cmd = 'Copilot',
    event = 'InsertEnter',
    opts = {
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = { accept = false, next = '<M-]>', prev = '<M-[>', dismiss = '<C-]>' },
      },
      panel = { enabled = false },
      -- copilot.lua disables these by default; copilot.vim (gvim) did not
      filetypes = { markdown = true, yaml = true },
    },
  },
  {
    'CopilotC-Nvim/CopilotChat.nvim',
    dependencies = { 'zbirenbaum/copilot.lua', 'nvim-lua/plenary.nvim' },
    cmd = { 'CopilotChat', 'CopilotChatOpen', 'CopilotChatToggle' },
    init = function()
      vim.keymap.set('n', '<leader>cp', ':CopilotChatOpen<CR>', { desc = 'Copilot Chat' })
    end,
    opts = {},
  },
}
