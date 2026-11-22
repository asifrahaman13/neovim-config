-- Helm charts: filetype + syntax so yamlls does not lint Go templates as YAML.
-- LSP: helm_ls is registered in init.lua (mason).

vim.filetype.add {
  pattern = {
    ['.*/templates/.*%.ya?ml'] = 'helm',
    ['.*/templates/.*%.tpl'] = 'helm',
    ['.*/charts/.*/templates/.*%.ya?ml'] = 'helm',
    ['.*/charts/.*/templates/.*%.tpl'] = 'helm',
  },
}

-- Prefer YAML treesitter highlighting inside Helm templates when available.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'helm',
  callback = function(args)
    pcall(vim.treesitter.start, args.buf, 'yaml')
  end,
})

return {
  {
    'towolf/vim-helm',
    ft = { 'helm', 'yaml.helm-values' },
    lazy = false, -- ftdetect must run before yamlls attaches
  },
}
