# My Neovim Configuration

Custom Neovim configuration based on kickstart.nvim with additional enhancements.

## Features

- **Theme**: One Dark Pro with custom background color (#16181D)
- **Syntax Highlighting**: Full Treesitter support for multiple languages
- **File Explorer**: nvim-tree on the right side
- **Git Integration**: gitsigns for git changes visualization
- **LSP Support**: Configured for Go, Python, JavaScript/TypeScript
- **Icons**: Material Design icons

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
- Fixed query loading issues for accurate highlighting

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

- Custom background color: `#16181D`
- Disabled LSP document highlighting (was causing white text issues)
- Fixed Treesitter query loading
- Disabled OneDarkPro custom queries that had undefined highlight groups

## Troubleshooting

If syntax highlighting doesn't work:
1. Run `:checkhealth vim.treesitter`
2. Ensure parsers are installed: `:TSInstall python go javascript typescript`
3. Check that termguicolors is enabled: `:set termguicolors?`

## Requirements

- Neovim >= 0.10
- Git
- A terminal with true color support
- (Optional) Nerd Font for icons

## Credits

Based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)
