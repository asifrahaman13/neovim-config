-- Ghost text while typing. Installed from GitHub so the published tree is what runs.
return {
  {
    'asifrahaman13/neovim-autocomplete',
    build = 'cargo build --release -p neovim-autocomplete-sidecar',
    lazy = false,
    config = function()
      require('neovim-autocomplete').setup({
        provider = 'grok',
        auto_trigger = true,
        debounce_ms = 200,
        max_tokens = 1024,
        model = 'grok-4.3',
        accept_keymap = '<M-l>',
        dismiss_keymap = '<C-]>',
      })
    end,
  },
}
