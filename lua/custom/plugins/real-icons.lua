-- Exact VS Code / Cursor Material Icon Theme (PNG/SVG via Kitty graphics).
-- Requires: Kitty or Ghostty, ImageMagick (`magick`), termguicolors.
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
    }

    -- Prefer the Material Icon Theme already installed in Cursor.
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
