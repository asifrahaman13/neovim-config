return {
{ -- Enhanced ToggleTerm with multiple terminal support
    'akinsho/toggleterm.nvim',
    version = '*',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    config = function()
      local term_bg = '#1a1b26'
      -- nvim-tree width is 30; vertical term = 3x that
      local nvim_tree_width = 30
      require('toggleterm').setup {
        size = function(term)
          if term.direction == 'vertical' then
            return nvim_tree_width * 3
          end
          return 15
        end,
        open_mapping = [[<c-\>]], -- Ctrl + \ for main terminal
        direction = 'horizontal',
        float_opts = {
          border = 'rounded',
          winblend = 0,
        },
        shade_terminals = false,
        highlights = {
          Normal = { guibg = term_bg },
          NormalFloat = { guibg = term_bg },
          FloatBorder = { guibg = term_bg, guifg = '#414868' },
        },
        start_in_insert = true,
        close_on_exit = true,
      }

      -- Multiple terminal keymaps (1-9 terminals!)
      for i = 1, 9 do
        vim.keymap.set('n', '<leader>' .. i, '<cmd>ToggleTerm ' .. i .. '<CR>',
          { desc = 'Toggle Terminal ' .. i })
      end

      -- Additional terminal management
      vim.keymap.set('n', '<leader>tt', '<cmd>ToggleTerm<CR>', { desc = 'Toggle Last Terminal' })
      vim.keymap.set('n', '<leader>tv', '<cmd>ToggleTerm direction=vertical<CR>', { desc = 'Vertical Terminal' })
      vim.keymap.set('n', '<leader>tf', '<cmd>ToggleTerm direction=float<CR>', { desc = 'Floating Terminal' })

      -- Custom terminal list (since telescope-toggleterm might not be available)
      vim.keymap.set('n', '<leader>tl', function()
        local terminals = {}
        for i = 1, 9 do
          local term = require('toggleterm.terminal').get(i)
          if term then
            table.insert(terminals, {
              id = i,
              cmd = term.cmd or 'bash',
              dir = term.dir or vim.fn.getcwd(),
              active = term:is_open()
            })
          end
        end

        if #terminals == 0 then
          print("No terminals created yet. Use <leader>1-9 to create terminals.")
          return
        end

        vim.ui.select(terminals, {
          prompt = 'Select Terminal:',
          format_item = function(item)
            local status = item.active and "🟢" or "⭕"
            return string.format("%s Terminal %d (%s) - %s", status, item.id, item.cmd, item.dir)
          end,
        }, function(choice)
          if choice then
            vim.cmd('ToggleTerm ' .. choice.id)
          end
        end)
      end, { desc = 'List All Terminals' })

      -- Terminal mode keymaps for easy navigation
      vim.keymap.set('t', '<C-h>', '<C-\\><C-N><C-w>h', { desc = 'Navigate left from terminal' })
      vim.keymap.set('t', '<C-j>', '<C-\\><C-N><C-w>j', { desc = 'Navigate down from terminal' })
      vim.keymap.set('t', '<C-k>', '<C-\\><C-N><C-w>k', { desc = 'Navigate up from terminal' })
      vim.keymap.set('t', '<C-l>', '<C-\\><C-N><C-w>l', { desc = 'Navigate right from terminal' })

      -- Quick terminal switching in terminal mode
      for i = 1, 9 do
        vim.keymap.set('t', '<C-' .. i .. '>', '<C-\\><C-N><cmd>ToggleTerm ' .. i .. '<CR>',
          { desc = 'Switch to Terminal ' .. i })
      end
    end,
  }
}
