return {
{ -- File explorer on the right
    'nvim-tree/nvim-tree.lua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1

      require('nvim-tree').setup {
        view = {
          side = 'left',
          width = 30,
        },
        filters = {
          dotfiles = false,
          -- Show gitignored locals (bruno/.env, docs/bruno.env, etc.)
          git_ignored = false,
        },
        actions = {
          open_file = {
            quit_on_open = false,
          },
        },
        renderer = {
          highlight_git = true,
          root_folder_label = false,
          indent_markers = { enable = false },
          highlight_opened_files = 'none',
        },
        hijack_netrw = true,
        -- Stay on the folder you opened (`nvim .`), don't climb to git root
        sync_root_with_cwd = true,
        respect_buf_cwd = true,
        update_focused_file = {
          enable = true,
          update_root = false,
        },
      }

      -- Keep cwd as the directory passed to `nvim .`
      vim.api.nvim_create_autocmd('VimEnter', {
        group = vim.api.nvim_create_augroup('nvim-tree-startup-cwd', { clear = true }),
        nested = true,
        callback = function()
          local arg = vim.fn.argv(0)
          if arg ~= '' and vim.fn.isdirectory(arg) == 1 then
            vim.cmd.cd(vim.fn.fnamemodify(arg, ':p'))
          end
        end,
      })

      vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { desc = 'Toggle file explorer' })
      vim.keymap.set('n', '<leader>\\', ':NvimTreeFindFileToggle<CR>', { desc = 'Toggle file explorer (reveal)' })
      vim.keymap.set('n', '\\', ':NvimTreeFindFileToggle<CR>', { desc = 'Toggle file explorer (reveal)' })

      vim.api.nvim_create_user_command('Explore', function()
        vim.cmd 'NvimTreeOpen'
      end, { desc = 'Open file explorer (nvim-tree)' })

      vim.api.nvim_create_user_command('E', function()
        vim.cmd 'NvimTreeOpen'
      end, { desc = 'Open file explorer (nvim-tree)' })
    end,
  }
}
