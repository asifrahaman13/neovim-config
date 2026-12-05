return {
{ -- Highlight, edit, and navigate code (nvim-treesitter main / Neovim 0.12+)
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      -- Broken default Xcode 27 SDK breaks parser compiles; prefer a working SDK.
      local sdk = '/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk'
      if vim.uv.fs_stat(sdk) then
        vim.env.SDKROOT = sdk
      end

      local parsers = {
        'bash',
        'c',
        -- cedar registered in lua/custom/plugins/cedar.lua (not in upstream list)
        'diff',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'go',
        'python',
        'javascript',
        'typescript',
        'tsx',
        'json',
        'yaml',
        'toml',
        'dockerfile',
        'rust',
        'hcl',
        'terraform',
      }

      require('nvim-treesitter').install(parsers)

      local function start_highlight(buf)
        if not vim.api.nvim_buf_is_valid(buf) then
          return false
        end
        local ft = vim.bo[buf].filetype
        if ft == '' then
          return false
        end
        local lang = vim.treesitter.language.get_lang(ft) or ft
        if not pcall(vim.treesitter.language.add, lang) then
          return false
        end
        if not pcall(vim.treesitter.start, buf, lang) then
          return false
        end
        pcall(function()
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end)
        return true
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-highlight', { clear = true }),
        callback = function(args)
          if start_highlight(args.buf) then
            return
          end
          -- Parser or filetype registration may finish after this event.
          vim.schedule(function()
            start_highlight(args.buf)
          end)
        end,
      })

      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
          start_highlight(buf)
        end
      end
    end,
  }
}
