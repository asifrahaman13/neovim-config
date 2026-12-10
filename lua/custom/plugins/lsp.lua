return {
{
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      -- Mason must be loaded before its dependents so we need to set it up here.
      -- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
      { 'williamboman/mason.nvim', opts = {} },
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      { 'j-hui/fidget.nvim', opts = {} },

      -- Allows extra capabilities provided by nvim-cmp
      'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
      -- Brief aside: **What is LSP?**
      --
      -- LSP is an initialism you've probably heard, but might not understand what it is.
      --
      -- LSP stands for Language Server Protocol. It's a protocol that helps editors
      -- and language tooling communicate in a standardized fashion.
      --
      -- In general, you have a "server" which is some tool built to understand a particular
      -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
      -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
      -- processes that communicate with some "client" - in this case, Neovim!
      --
      -- LSP provides Neovim with features like:
      --  - Go to definition
      --  - Find references
      --  - Autocompletion
      --  - Symbol Search
      --  - and more!
      --
      -- Thus, Language Servers are external tools that must be installed separately from
      -- Neovim. This is where `mason` and related plugins come into play.
      --
      -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
      -- and elegantly composed help section, `:help lsp-vs-treesitter`

      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that Lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Telescope defaults ignore node_modules/ and dist/. That is fine for
          -- find_files, but LSP jumps into packages land there (e.g. .d.mts under
          -- node_modules/@pkg/dist/), so those pickers must not inherit the ignore.
          local telescope_lsp = function(picker)
            return function()
              require('telescope.builtin')[picker] { file_ignore_patterns = {} }
            end
          end

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          map('gd', telescope_lsp 'lsp_definitions', '[G]oto [D]efinition')

          -- Find references for the word under your cursor.
          map('gr', telescope_lsp 'lsp_references', '[G]oto [R]eferences')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gI', telescope_lsp 'lsp_implementations', '[G]oto [I]mplementation')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('<leader>D', telescope_lsp 'lsp_type_definitions', 'Type [D]efinition')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

          -- Rename the variable under your cursor.
          --  Most Language Servers support renaming across files, etc.
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')

          -- Execute a code action, usually your cursor needs to be on top of an error
          -- or a suggestion from your LSP for this to activate.
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
          ---@param client vim.lsp.Client
          ---@param method vim.lsp.protocol.Method
          ---@param bufnr? integer some lsp support methods only in specific files
          ---@return boolean
          local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
              return client:supports_method(method, bufnr)
            else
              return client.supports_method(method, { bufnr = bufnr })
            end
          end

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          --    See `:help CursorHold` for information about when this is executed
          --
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          -- DISABLED: This causes white text when LSP is active
          -- local client = vim.lsp.get_client_by_id(event.data.client_id)
          -- if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
          --   local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
          --   vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          --     buffer = event.buf,
          --     group = highlight_augroup,
          --     callback = vim.lsp.buf.document_highlight,
          --   })
          --
          --   vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          --     buffer = event.buf,
          --     group = highlight_augroup,
          --     callback = vim.lsp.buf.clear_references,
          --   })
          --
          --   vim.api.nvim_create_autocmd('LspDetach', {
          --     group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          --     callback = function(event2)
          --       vim.lsp.buf.clear_references()
          --       vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          --     end,
          --   })
          -- end

          -- The following code creates a keymap to toggle inlay hints in your
          -- code, if the language server you are using supports them
          --
          -- This may be unwanted, since they displace some of your code
          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end

          -- Enable semantic tokens for Python to ensure import highlighting works
          -- Note: This may override some Treesitter highlights, but ensures imports are highlighted
          -- if vim.bo[event.buf].filetype == 'python' and client then
          --   client.server_capabilities.semanticTokensProvider = false
          -- end
        end,
      })

      -- Diagnostic Config
      -- See :help vim.diagnostic.Opts
      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = {
          source = 'if_many',
          spacing = 2,
          format = function(diagnostic)
            local diagnostic_message = {
              [vim.diagnostic.severity.ERROR] = diagnostic.message,
              [vim.diagnostic.severity.WARN] = diagnostic.message,
              [vim.diagnostic.severity.INFO] = diagnostic.message,
              [vim.diagnostic.severity.HINT] = diagnostic.message,
            }
            return diagnostic_message[diagnostic.severity]
          end,
        },
      }

      -- LSP servers and clients are able to communicate to each other what features they support.
      --  By default, Neovim doesn't support everything that is in the LSP specification.
      --  When you add nvim-cmp, luasnip, etc. Neovim now has *more* capabilities.
      --  So, we create new capabilities with nvim cmp, and then broadcast that to the servers.
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

      -- Enable semantic token capabilities for enhanced syntax highlighting
      capabilities.textDocument.semanticTokens = {
        dynamicRegistration = false,
        tokenTypes = {
          'namespace',
          'type',
          'class',
          'enum',
          'interface',
          'struct',
          'typeParameter',
          'parameter',
          'variable',
          'property',
          'enumMember',
          'event',
          'function',
          'method',
          'macro',
          'keyword',
          'modifier',
          'comment',
          'string',
          'number',
          'regexp',
          'operator',
        },
        tokenModifiers = {
          'declaration',
          'definition',
          'readonly',
          'static',
          'deprecated',
          'abstract',
          'async',
          'modification',
          'documentation',
          'defaultLibrary',
        },
        formats = { 'relative' },
      }

      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Add any additional override configuration in the following tables. Available keys are:
      --  - cmd (table): Override the default command used to start the server
      --  - filetypes (table): Override the default list of associated filetypes for the server
      --  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
      --  - settings (table): Override the default settings passed when initializing the server.
      --        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
      local servers = {
        gopls = {
          settings = {
            gopls = {
              -- phinite-e2e suites are //go:build e2e. Without this tag gopls
              -- ignores those files ("no package metadata") and gd fails.
              buildFlags = { '-tags=e2e' },
              env = { GOFLAGS = '-tags=e2e' },
              gofumpt = true,
              analyses = { unusedparams = true },
              staticcheck = true,
              semanticTokens = true,
            },
          },
        },
        pyright = {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = 'basic',
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = 'workspace',
              },
            },
          },
        },
        ts_ls = {
          settings = {
            typescript = {
              inlayHints = {
                includeInlayParameterNameHints = 'all',
                includeInlayFunctionParameterTypeHints = true,
                includeInlayVariableTypeHints = true,
                includeInlayFunctionLikeReturnTypeHints = true,
              },
              preferences = {
                includePackageJsonAutoImports = 'auto',
                importModuleSpecifierPreference = 'shortest',
              },
            },
            javascript = {
              inlayHints = {
                includeInlayParameterNameHints = 'all',
                includeInlayFunctionParameterTypeHints = true,
                includeInlayVariableTypeHints = true,
              },
              preferences = {
                includePackageJsonAutoImports = 'auto',
                importModuleSpecifierPreference = 'shortest',
              },
            },
          },
        },
        lua_ls = {
          settings = {
            Lua = {
              completion = { callSnippet = 'Replace' },
            },
          },
        },
        bashls = {},
        jsonls = {},
        -- Plain YAML only. Helm templates use filetype `helm` + helm_ls (see custom/plugins/helm.lua).
        yamlls = {
          filetypes = { 'yaml', 'yaml.docker-compose', 'yaml.gitlab' },
        },
        helm_ls = {
          settings = {
            ['helm-ls'] = {
              yamlls = {
                enabled = true,
                path = 'yaml-language-server',
                -- Keep template diagnostics under helm_ls so {{ }} is not treated as invalid YAML.
                showDiagnosticsDirectly = false,
              },
            },
          },
        },
        html = {},
        cssls = {},
        dockerls = {},
        docker_compose_language_service = {},
        marksman = {},
        taplo = {},
        eslint = {},
        -- Prefer rustup's rust-analyzer (matches rustc). Mason's copy is often
        -- months stale and sits earlier on PATH, so gd into std (Option, etc.) breaks.
        clangd = {},
        rust_analyzer = {
          cmd = { vim.fn.expand '~/.cargo/bin/rust-analyzer' },
          settings = {
            ['rust-analyzer'] = {
              cargo = { allFeatures = true },
              check = { command = 'clippy' },
              procMacro = { enable = true },
            },
          },
        },
        -- HashiCorp language server: same semantic tokens as the VS Code extension.
        terraformls = {},
      }

      -- Mason: LSPs above + formatters/linters for Conform
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua',
        'prettier',
        'prettierd',
        'ruff',
        'gofumpt',
        'goimports',
        'golines',
        'shfmt',
        'shellcheck',
        'hadolint',
        'markdownlint',
        'yamlfmt',
        -- Debuggers and the Java language server (started by nvim-jdtls, not here).
        'jdtls',
        'debugpy',
        'delve',
        'js-debug-adapter',
        'codelldb',
        'java-debug-adapter',
        'java-test',
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- Neovim 0.11+ / mason-lspconfig v2: configure via vim.lsp.config, then
      -- automatic_enable calls vim.lsp.enable(). The old handlers +
      -- lspconfig[server].setup path is ignored, so settings never applied.
      for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        if server_name == 'terraformls' then
          local semantic = server.capabilities.textDocument.semanticTokens
          vim.list_extend(semantic.tokenTypes, {
            'hcl-attrName',
            'hcl-blockType',
            'hcl-blockLabel',
            'hcl-bool',
            'hcl-string',
            'hcl-number',
            'hcl-objectKey',
            'hcl-mapKey',
            'hcl-keyword',
            'hcl-referenceStep',
            'hcl-typeComplex',
            'hcl-typePrimitive',
            'hcl-functionName',
          })
          -- defaultLibrary is how terraform-ls reports hcl-dependent. It collides with
          -- terraform-type on resource types, so drop it and keep the type/name split.
          semantic.tokenModifiers = vim.tbl_filter(function(name)
            return name ~= 'defaultLibrary'
          end, semantic.tokenModifiers)
          vim.list_extend(semantic.tokenModifiers, { 'terraform-name', 'terraform-type' })
        end
        vim.lsp.config(server_name, server)
      end

      require('mason-lspconfig').setup {
        ensure_installed = {}, -- installs are driven by mason-tool-installer above
        -- nvim-jdtls attaches the Java debug bundles itself.
        automatic_enable = { exclude = { 'jdtls' } },
      }
      -- Binary is on PATH; don't wait for Mason's copy before enabling.
      -- This Neovim build has no vim.lsp.codelens.enable; the bundled config calls it.
      if not vim.lsp.codelens.enable then
        vim.lsp.codelens.enable = function() end
      end
      vim.lsp.enable 'terraformls'
    end,
  }
}
