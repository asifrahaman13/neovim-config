return {
-- For the inline documentation
  {
    'nvimdev/lspsaga.nvim',
    event = 'LspAttach',
    dependencies = {
      'nvim-tree/nvim-web-devicons',
      'nvim-treesitter/nvim-treesitter',
    },
    config = function()
      require('lspsaga').setup {
        ui = {
          border = 'rounded',
          code_action = '💡',
        },
        lightbulb = {
          enable = false,
        },
        symbol_in_winbar = {
          enable = false,
        },
      }

      local keymap = vim.keymap.set

      -- Hover documentation
      keymap('n', 'K', '<cmd>Lspsaga hover_doc<CR>', { desc = 'Hover Documentation' })

      -- Code actions
      keymap('n', '<leader>ca', '<cmd>Lspsaga code_action<CR>', { desc = 'Code Action' })

      -- Rename
      keymap('n', '<leader>rn', '<cmd>Lspsaga rename<CR>', { desc = 'Rename Symbol' })

      -- Finder (references + definitions popup)
      keymap('n', 'gh', '<cmd>Lspsaga lsp_finder<CR>', { desc = 'LSP Finder' })

      -- Show line diagnostics
      keymap('n', '<leader>sd', '<cmd>Lspsaga show_line_diagnostics<CR>', { desc = 'Line Diagnostics' })
    end,
  }
}
