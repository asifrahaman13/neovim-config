-- Recent folders / projects (VS Code-style)
return {
  {
    'ahmedkhalf/project.nvim',
    lazy = false,
    priority = 90,
    dependencies = { 'nvim-telescope/telescope.nvim' },
    config = function()
      require('project_nvim').setup {
        detection_methods = { 'pattern', 'lsp' },
        patterns = { '.git', 'Makefile', 'package.json', 'go.mod', 'Cargo.toml', 'pyproject.toml' },
        show_hidden = false,
        silent_chdir = true,
        scope_chdir = 'global',
      }
      pcall(require('telescope').load_extension, 'projects')

      vim.keymap.set('n', '<leader>sp', '<cmd>Telescope projects<CR>', { desc = '[S]earch [P]rojects' })
    end,
  },
}
