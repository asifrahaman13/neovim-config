-- Exact VS Code / Cursor Material Icon Theme (PNG/SVG via Kitty graphics).
-- Cedar: Material has no cedar icons — use official cedar-policy.vscode-cedar SVGs.
-- Docs: https://github.com/Mirsmog/real-icons.nvim

---@return string|nil
local function find_cursor_material_theme()
  local matches = vim.fn.glob('~/.cursor/extensions/pkief.material-icon-theme-*', false, true)
  if type(matches) == 'table' and #matches > 0 then
    table.sort(matches)
    return matches[#matches]
  end
  return nil
end

local material_path = find_cursor_material_theme()
local cedar_icon_dir = vim.fn.stdpath('config') .. '/icons/cedar'

return {
  'Mirsmog/real-icons.nvim',
  lazy = false,
  build = ':RealIcons install',
  opts = (function()
    local opts = {
      integrations = {
        nvim_tree = true,
        telescope = true,
        mini_statusline = true,
      },
      overrides = {
        -- Official Cedar language icons from cedar-policy.vscode-cedar
        extensions = {
          cedar = cedar_icon_dir .. '/cedar.svg',
          cedarschema = cedar_icon_dir .. '/cedarschema.svg',
        },
        filenames = {
          ['policies.cedar'] = cedar_icon_dir .. '/cedar.svg',
          ['trading.cedarschema'] = cedar_icon_dir .. '/cedarschema.svg',
          ['cedarschema'] = cedar_icon_dir .. '/cedarschema.svg',
        },
        folders = {
          cedar = cedar_icon_dir .. '/folder-cedar.svg',
        },
      },
    }

    if material_path then
      opts.pack = 'material_cursor'
      opts.packs = {
        material_cursor = {
          type = 'vscode',
          path = material_path,
          theme = 'material-icon-theme',
        },
      }
    end

    return opts
  end)(),
}
