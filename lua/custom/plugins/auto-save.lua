return {
-- Auto save
  {
    'okuuva/auto-save.nvim',
    config = function()
      require('auto-save').setup {
        enabled = true,
        trigger_events = {
          immediate_save = { 'BufLeave', 'FocusLost' },
          defer_save = { 'InsertLeave', 'TextChanged' },
          cancel_deferred_save = { 'InsertEnter' },
        },
        debounce_delay = 200,
        condition = function(buf)
          return vim.bo[buf].modifiable and vim.bo[buf].modified and vim.fn.expand '%' ~= ''
        end,
      }
    end,
  }
}
