-- dotenv filetype + highlight for .env / .env.example / bruno.env*
-- Upstream nvim-treesitter (main) no longer ships a dotenv parser; use bash grammar.

vim.filetype.add {
  filename = {
    ['.env'] = 'dotenv',
    ['.env.example'] = 'dotenv',
    ['.env.local'] = 'dotenv',
    ['.env.development'] = 'dotenv',
    ['.env.production'] = 'dotenv',
    ['.env.test'] = 'dotenv',
  },
  pattern = {
    ['.*%.env%.[%w_.-]+'] = 'dotenv',
    ['.*%.env'] = 'dotenv',
  },
}

-- Highlight dotenv buffers with the bash treesitter grammar (KEY=value).
pcall(vim.treesitter.language.register, 'bash', { 'dotenv' })

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'dotenv',
  callback = function(args)
    pcall(vim.treesitter.start, args.buf, 'bash')
  end,
})

return {}
