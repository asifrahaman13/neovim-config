-- DAP for Python, Go, JavaScript, TypeScript, Rust, C, and C++.
-- Java is started from lua/custom/plugins/java.lua.
return {
  'mfussenegger/nvim-dap',
  dependencies = {
    'rcarriga/nvim-dap-ui',
    'nvim-neotest/nvim-nio',
    'theHamsta/nvim-dap-virtual-text',
    'williamboman/mason.nvim',
    'jay-babu/mason-nvim-dap.nvim',
    'mfussenegger/nvim-dap-python',
    'leoluz/nvim-dap-go',
  },
  keys = {
    { '<F5>', function() require('dap').continue() end, desc = 'Debug: Start/Continue' },
    { '<F10>', function() require('dap').step_over() end, desc = 'Debug: Step Over' },
    { '<F11>', function() require('dap').step_into() end, desc = 'Debug: Step Into' },
    { '<F12>', function() require('dap').step_out() end, desc = 'Debug: Step Out' },
    { '<leader>dc', function() require('dap').continue() end, desc = 'Debug: Start/Continue' },
    { '<leader>do', function() require('dap').step_over() end, desc = 'Debug: Step Over' },
    { '<leader>di', function() require('dap').step_into() end, desc = 'Debug: Step Into' },
    { '<leader>dO', function() require('dap').step_out() end, desc = 'Debug: Step Out' },
    { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'Debug: Toggle Breakpoint' },
    {
      '<leader>dB',
      function()
        require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
      end,
      desc = 'Debug: Conditional Breakpoint',
    },
    {
      '<leader>du',
      function()
        require('dapui').toggle { reset = true }
        vim.schedule(function()
          local ok, api = pcall(require, 'nvim-tree.api')
          if ok and api.tree.is_visible() then
            api.tree.resize { absolute = 30 }
          end
        end)
      end,
      desc = 'Debug: Toggle UI',
    },
    { '<leader>dt', function() require('dap').terminate() end, desc = 'Debug: Terminate' },
    { '<leader>dr', function() require('dap').restart() end, desc = 'Debug: Restart' },
  },
  config = function()
    local dap = require 'dap'
    local dapui = require 'dapui'

    require('mason-nvim-dap').setup {
      automatic_installation = true,
      handlers = {},
      ensure_installed = {
        'debugpy',
        'delve',
        'js-debug-adapter',
        'codelldb',
        'java-debug-adapter',
      },
    }

    require('nvim-dap-virtual-text').setup { commented = true }
    -- Sidebar on the right. The default left tray sits beside nvim-tree and
    -- leaves that tree wider every time the debugger closes.
    dapui.setup {
      layouts = {
        {
          elements = {
            { id = 'scopes', size = 0.25 },
            { id = 'breakpoints', size = 0.25 },
            { id = 'stacks', size = 0.25 },
            { id = 'watches', size = 0.25 },
          },
          size = 40,
          position = 'right',
        },
        {
          elements = {
            { id = 'repl', size = 0.5 },
            { id = 'console', size = 0.5 },
          },
          size = 10,
          position = 'bottom',
        },
      },
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      controls = {
        icons = {
          pause = '⏸',
          play = '▶',
          step_into = '⏎',
          step_over = '⏭',
          step_out = '⏮',
          step_back = 'b',
          run_last = '▶▶',
          terminate = '⏹',
          disconnect = '⏏',
        },
      },
    }

    local tree_width = 30
    local function restore_tree()
      vim.schedule(function()
        local ok, api = pcall(require, 'nvim-tree.api')
        if ok and api.tree.is_visible() then
          api.tree.resize { absolute = tree_width }
        end
      end)
    end

    local function open_ui()
      dapui.open()
    end

    local function close_ui()
      dapui.close()
      restore_tree()
    end

    vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
    vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DiagnosticWarn' })

    dap.listeners.after.event_initialized['dapui_config'] = open_ui
    dap.listeners.before.event_terminated['dapui_config'] = close_ui
    dap.listeners.before.event_exited['dapui_config'] = close_ui

    local py = vim.fn.stdpath 'data' .. '/mason/packages/debugpy/venv/bin/python'
    if vim.fn.executable(py) == 1 then
      require('dap-python').setup(py)
    end

    require('dap-go').setup { delve = { detached = true } }

    local js_debug = vim.fn.stdpath 'data' .. '/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js'
    dap.adapters['pwa-node'] = {
      type = 'server',
      host = 'localhost',
      port = '${port}',
      executable = {
        command = 'node',
        args = { js_debug, '${port}' },
      },
    }
    for _, lang in ipairs { 'javascript', 'typescript', 'javascriptreact', 'typescriptreact' } do
      dap.configurations[lang] = {
        {
          type = 'pwa-node',
          request = 'launch',
          name = 'Launch current file',
          program = '${file}',
          cwd = '${workspaceFolder}',
          sourceMaps = true,
        },
        {
          type = 'pwa-node',
          request = 'attach',
          name = 'Attach to process',
          processId = require('dap.utils').pick_process,
          cwd = '${workspaceFolder}',
        },
      }
    end

    dap.adapters.codelldb = {
      type = 'server',
      port = '${port}',
      executable = {
        command = vim.fn.stdpath 'data' .. '/mason/bin/codelldb',
        args = { '--port', '${port}' },
      },
    }
    local native = {
      {
        name = 'Launch executable',
        type = 'codelldb',
        request = 'launch',
        program = function()
          return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
        end,
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
      },
    }
    dap.configurations.c = native
    dap.configurations.cpp = native
    dap.configurations.rust = {
      {
        name = 'Launch cargo binary',
        type = 'codelldb',
        request = 'launch',
        program = function()
          return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/target/debug/', 'file')
        end,
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
      },
    }

    pcall(function()
      require('which-key').add { { '<leader>d', group = 'Debug' } }
    end)
  end,
}
