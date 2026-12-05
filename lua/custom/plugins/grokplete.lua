-- grokplete: ghost text while typing. Rust sidecar, no instruction float.
return {
  {
    dir = '/home/asifr/code/plugin',
    name = 'grokplete',
    lazy = false,
    config = function()
      require('grokplete').setup({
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
