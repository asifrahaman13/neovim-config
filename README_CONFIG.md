# My Neovim Configuration

Custom Neovim configuration based on kickstart.nvim with additional enhancements.

## Features

- **Theme**: One Dark Pro Night Flat (`#16191d`, flat UI matching VS Code Binaryify)
- **Syntax Highlighting**: Treesitter (main-branch API)
- **File Explorer**: nvim-tree on the right side
- **Git Integration**: gitsigns for git changes visualization
- **LSP Support**: Configured for Go, Python, JavaScript/TypeScript
- **Icons**: Exact VS Code Material Icon Theme via `real-icons.nvim` (Kitty image icons) + Nerd Font glyph fallback

## Supported Languages

- Python (pyright)
- Go (gopls)
- JavaScript/TypeScript (ts_ls)
- Lua (lua_ls)
- And more...

## Installation

1. Backup your existing config (if any):
   ```bash
   mv ~/.config/nvim ~/.config/nvim.backup
   ```

2. Clone this repository:
   ```bash
   git clone https://github.com/asifrahaman13/neovim-config.git ~/.config/nvim
   ```

3. Start Neovim:
   ```bash
   nvim
   ```

4. The plugins will automatically install on first launch.

## Key Features

### Treesitter Syntax Highlighting
- Proper syntax highlighting for all major programming languages

### File Explorer
- Toggle with `<Space>e`
- Located on the right side
- Material icons

### LSP Features
- Go to definition: `gd`
- Find references: `gr`
- Rename: `<Space>rn`
- Code actions: `<Space>ca`

### Fuzzy Finding (Telescope)
- Find files: `<Space>sf`
- Live grep: `<Space>sg`
- Recent files: `<Space>s.`

## Customizations

- Theme: One Dark Pro Night Flat (`editor.background` / `sideBar.background` = `#16191d`)
- Flat UI: sidebar, statusline, and editor share the same background
- Cursor line `#2c313c`, selection `#3e4452`, line numbers `#667187`

## Troubleshooting

If syntax highlighting doesn't work:
1. Run `:checkhealth vim.treesitter`
2. Ensure parsers are installed: `:TSInstall python go javascript typescript`
3. Check that termguicolors is enabled: `:set termguicolors?`

If theme looks wrong after changing colors:
```bash
rm -rf ~/.cache/nvim/onedarkpro
```

## Requirements

- Neovim >= 0.10
- Git
- A terminal with true color support
- (Optional) Nerd Font for icons

## Credits

Based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)
Theme matched to [Binaryify One Dark Pro Night Flat](https://github.com/Binaryify/OneDark-Pro)
