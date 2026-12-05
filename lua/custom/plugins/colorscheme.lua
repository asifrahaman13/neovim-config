return {
{ -- One Dark Pro + Tokyo Night kitty bg (#1a1b26)
    'olimorris/onedarkpro.nvim',
    lazy = false,
    priority = 1000,
    config = function()
      -- Same bg as previous Tokyo Night kitty theme
      local bg = '#1a1b26'
      local float_bg = '#1f2335'
      local cursorline = '#292e42'
      local selection = '#3e4452'
      local border = '#414868'

      require('onedarkpro').setup {
        colors = {
          onedark = {
            bg = bg,
            black = bg,
            cursorline = cursorline,
            selection = selection,
            color_column = cursorline,
            fold = '#30333d',
            line_number = '#667187',
            indentline = '#3b4048',
            float_bg = float_bg,
            bg_statusline = bg,
          },
        },
        styles = {
          comments = 'NONE',
          keywords = 'NONE',
        },
        highlights = {
          Normal = { bg = bg },
          NormalNC = { bg = bg },
          NormalFloat = { bg = float_bg },
          FloatBorder = { fg = border, bg = float_bg },
          SignColumn = { bg = bg },
          EndOfBuffer = { fg = bg, bg = bg },
          CursorLine = { bg = cursorline },
          CursorLineNr = { fg = '#abb2bf', bg = cursorline },
          LineNr = { fg = '#667187', bg = bg },
          Visual = { bg = selection },
          WinSeparator = { fg = border, bg = bg },
          TelescopeNormal = { bg = bg },
          TelescopeBorder = { fg = border, bg = bg },
          NvimTreeNormal = { bg = bg },
          NvimTreeEndOfBuffer = { fg = bg, bg = bg },
          -- Keep embedded terminal same bg as editor
          TermNormal = { bg = bg },
          TermNormalNC = { bg = bg },
          ToggleTerm1 = { bg = bg },
          Comment = { italic = false },
          ['@comment'] = { italic = false },
          ['@keyword.import'] = { fg = '${purple}' },
          ['@module'] = { fg = '${yellow}' },
          ['@odp.import_module'] = { fg = '${yellow}' },
          ['@odp.import_from'] = { fg = '${purple}' },
        },
        options = {
          cursorline = true,
          transparency = false,
          terminal_colors = true,
        },
      }

      vim.cmd.colorscheme 'onedark'
      require('custom.terraform_hl').apply()
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('terraform-vscode-hl', { clear = true }),
        callback = function()
          require('custom.terraform_hl').apply()
        end,
      })
    end,
  }
}
