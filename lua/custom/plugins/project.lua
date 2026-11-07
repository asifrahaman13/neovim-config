-- Recent folders / projects (VS Code-style)
return {
  {
    'ahmedkhalf/project.nvim',
    lazy = false,
    priority = 90,
    dependencies = { 'nvim-telescope/telescope.nvim' },
    config = function()
      require('project_nvim').setup {
        -- Don't auto-chdir to git/project root (breaks `nvim .` + file tree).
        -- Telescope projects (`<leader>sp`) still switches projects manually.
        manual_mode = true,
        detection_methods = { 'pattern' },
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
