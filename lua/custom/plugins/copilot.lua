-- GitHub Copilot inline (ghost text) completions. Run `:Copilot auth` once.
return {
  {
    'zbirenbaum/copilot.lua',
    cmd = 'Copilot',
    event = 'InsertEnter',
    keys = {
      { '<leader>tc', '<cmd>Copilot toggle<CR>', desc = '[T]oggle [C]opilot' },
    },
    ---@type CopilotConfig
    opts = {
      panel = { enabled = false },
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = {
          accept = '<M-l>',
          accept_word = '<M-k>',
          accept_line = '<M-j>',
          next = '<M-]>',
          prev = '<M-[>',
          dismiss = '<C-]>',
        },
      },
      filetypes = {
        markdown = true,
        help = false,
        gitcommit = false,
        ['.'] = false,
      },
    },
  },
}
