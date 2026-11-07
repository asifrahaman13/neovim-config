return {
  {
    'likelikeslike/notebook.nvim',
    event = 'BufReadCmd *.ipynb',
    config = function()
      require('notebook').setup({
        max_output_lines = 20,
        lsp = {
          python = {
            {
              name = 'pyright',
              cmd = { vim.fn.exepath('pyright-langserver'), '--stdio' },
              settings = {
                python = {
                  analysis = {
                    typeCheckingMode = 'basic',
                    autoSearchPaths = true,
                    useLibraryCodeForTypes = true,
                    diagnosticMode = 'openFilesOnly',
                  },
                },
              },
            },
          },
        },
      })
    end,
  },
}
