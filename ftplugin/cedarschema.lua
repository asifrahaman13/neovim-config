-- Cedar schema: declaration-aware Vim syntax (not treesitter — grammar is policy-only).
vim.bo.commentstring = '// %s'
vim.bo.comments = '://'
vim.bo.suffixesadd = '.cedarschema'
vim.opt_local.iskeyword:remove({ ':' }) -- so User::Role splits for matches if needed
vim.opt_local.iskeyword:append({ '@-@', '_' })

-- Force a clean syntax load every time (avoids stale partial rules).
vim.b.current_syntax = nil
vim.cmd('syntax clear')
vim.cmd('runtime! syntax/cedarschema.vim')

pcall(vim.treesitter.stop, 0)
vim.b.ts_highlight = false
