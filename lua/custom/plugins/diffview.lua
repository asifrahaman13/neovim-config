-- VS Code / Cursor-style git diff UI
return {
  {
    'sindrets/diffview.nvim',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-tree/nvim-web-devicons' },
    cmd = { 'DiffviewOpen', 'DiffviewClose', 'DiffviewToggleFiles', 'DiffviewFocusFiles', 'DiffviewFileHistory' },
    keys = {
      { '<leader>dd', '<cmd>DiffviewOpen<CR>', desc = '[D]iffview open (git changes)' },
      { '<leader>df', '<cmd>DiffviewFileHistory %<CR>', desc = '[D]iff [f]ile history' },
      { '<leader>dq', '<cmd>DiffviewClose<CR>', desc = '[D]iffview [q]uit' },
    },
    opts = {
      enhanced_diff_hl = true,
      view = {
        default = { layout = 'diff2_horizontal' },
        merge_tool = { layout = 'diff3_horizontal' },
        file_history = { layout = 'diff2_horizontal' },
      },
      keymaps = {
        view = {
          { 'n', 'q', '<cmd>DiffviewClose<CR>', { desc = 'Close diffview' } },
        },
        file_panel = {
          { 'n', 'q', '<cmd>DiffviewClose<CR>', { desc = 'Close diffview' } },
        },
      },
    },
  },
}
