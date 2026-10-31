-- In-Neovim GitHub-style Markdown rendering (not browser)
return {
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
      'nvim-tree/nvim-web-devicons',
    },
    ft = { 'markdown' },
    opts = {
      render_modes = { 'n', 'c', 't' },
      heading = { border = true },
      code = { width = 'block', left_pad = 2, right_pad = 2 },
    },
    keys = {
      {
        '<leader>mp',
        function()
          require('render-markdown').toggle()
        end,
        desc = '[M]arkdown [P]review (in Neovim)',
      },
    },
  },
}
