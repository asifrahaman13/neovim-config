-- Cedar for nvim-treesitter `main` (Neovim 0.12+).
-- Policies (*.cedar): treesitter via chrnorm/tree-sitter-cedar
-- Schema (*.cedarschema): Vim syntax (grammar does not parse schema)

vim.filetype.add({
  extension = {
    cedar = 'cedar',
    cedarschema = 'cedarschema',
  },
  pattern = {
    ['.*%.cedarschema'] = 'cedarschema',
  },
})

-- Only map policy filetype to the cedar parser (not cedarschema).
pcall(vim.treesitter.language.register, 'cedar', { 'cedar' })

local function register_cedar_parser()
  require('nvim-treesitter.parsers').cedar = {
    install_info = {
      url = 'https://github.com/chrnorm/tree-sitter-cedar',
      revision = '5092204de4521a8d5a71bbf14adf2e1ded45b723',
      queries = 'queries',
    },
  }
end

vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  callback = register_cedar_parser,
})

vim.api.nvim_create_autocmd('User', {
  pattern = 'VeryLazy',
  once = true,
  callback = function()
    local ok_ts, ts = pcall(require, 'nvim-treesitter')
    if not ok_ts then
      return
    end
    register_cedar_parser()
    pcall(function()
      ts.install({ 'cedar' })
    end)
  end,
})

-- Ensure policy buffers get treesitter; schema stays on Vim syntax.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'cedar',
  callback = function(args)
    pcall(vim.treesitter.start, args.buf, 'cedar')
  end,
})

return {}
