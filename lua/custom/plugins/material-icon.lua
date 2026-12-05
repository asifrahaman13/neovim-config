return {
{ -- Material Design glyph icons (fallback when not in Kitty/Ghostty)
    'DaikyXendo/nvim-material-icon',
    lazy = false,
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require('nvim-web-devicons').setup {
        color_icons = true,
        default = true,
        -- Glyph fallback when real-icons/Kitty images unavailable.
        -- Colors match official Cedar SVGs (green / brown).
        override_by_extension = {
          cedar = {
            icon = '󰌾',
            color = '#71A621',
            cterm_color = '70',
            name = 'Cedar',
          },
          cedarschema = {
            icon = '󰘦',
            color = '#A65C19',
            cterm_color = '130',
            name = 'CedarSchema',
          },
        },
        override_by_filename = {
          ['policies.cedar'] = {
            icon = '󰌾',
            color = '#71A621',
            name = 'Cedar',
          },
          ['trading.cedarschema'] = {
            icon = '󰘦',
            color = '#A65C19',
            name = 'CedarSchema',
          },
        },
      }
    end,
  }
}
