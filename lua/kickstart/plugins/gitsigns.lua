-- Adds git related signs to the gutter, as well as utilities for managing changes
-- NOTE: gitsigns is already included in init.lua but contains only the base
-- config. This will add also the recommended keymaps.

return {
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end, { desc = 'Jump to next git [c]hange' })

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end, { desc = 'Jump to previous git [c]hange' })

        -- Actions
        -- visual mode
        map('v', '<leader>hs', function()
          gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git [s]tage hunk' })
        map('v', '<leader>hr', function()
          gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git [r]eset hunk' })
        -- normal mode
        map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
        map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
        map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
        map('n', '<leader>hu', gitsigns.stage_hunk, { desc = 'git [u]ndo stage hunk' })
        map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
        map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
        map('n', '<leader>hb', gitsigns.blame_line, { desc = 'git [b]lame line' })
        map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })
        map('n', '<leader>hD', function()
          gitsigns.diffthis '@'
        end, { desc = 'git [D]iff against last commit' })

        -- Side-by-side diff view (like VS Code)
        map('n', '<leader>gd', function()
          gitsigns.diffthis()
          vim.cmd('wincmd p') -- Go to previous window (the diff)
        end, { desc = '[G]it [d]iff side-by-side view' })

        -- Enhanced diff view with better layout
        map('n', '<leader>gD', function()
          -- Save current window
          local current_win = vim.api.nvim_get_current_win()

          -- Create vertical split for side-by-side diff
          vim.cmd('vsplit')
          gitsigns.diffthis()

          -- Go back to original window and diff against HEAD
          vim.api.nvim_set_current_win(current_win)
          gitsigns.diffthis('@')

          -- Set diff options for better visualization
          vim.wo.wrap = false
          vim.wo.scrollbind = true
          vim.wo.cursorbind = true

          -- Go to diff window and set same options
          vim.cmd('wincmd l')
          vim.wo.wrap = false
          vim.wo.scrollbind = true
          vim.wo.cursorbind = true
          vim.cmd('wincmd h') -- Go back to original
        end, { desc = '[G]it [D]iff vs HEAD side-by-side' })

        -- Close diff view
        map('n', '<leader>gq', function()
          vim.cmd('diffoff!')
          -- Close any diff buffers
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            local buf_name = vim.api.nvim_buf_get_name(buf)
            if buf_name:match('gitsigns://') then
              vim.api.nvim_win_close(win, false)
            end
          end
        end, { desc = '[G]it [q]uit diff view' })
        -- Toggles
        map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line' })
        map('n', '<leader>tD', gitsigns.toggle_deleted, { desc = '[T]oggle git show [D]eleted' })

        -- VS Code-like git panel (show all changes)
        map('n', '<leader>gs', function()
          vim.cmd('Git')  -- If you have fugitive installed, otherwise use a simple approach
        end, { desc = '[G]it [s]tatus panel' })

        -- Quick file diff (like Ctrl+Shift+G in VS Code)
        map('n', '<leader>gc', function()
          -- Create a horizontal split with git diff
          vim.cmd('split')
          local buf = vim.api.nvim_create_buf(false, true)
          vim.api.nvim_win_set_buf(0, buf)

          -- Run git diff and display it
          local file = vim.api.nvim_buf_get_name(vim.api.nvim_get_current_buf())
          if file and file ~= '' then
            local diff_cmd = 'git diff --no-index /dev/null ' .. vim.fn.shellescape(file) .. ' || git diff ' .. vim.fn.shellescape(file)
            local result = vim.fn.system(diff_cmd)
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(result, '\n'))
            vim.bo[buf].filetype = 'diff'
            vim.bo[buf].readonly = true
          end
        end, { desc = '[G]it [c]hanges in split' })
      end,
    },
  },
}
