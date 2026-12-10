-- Java debugging goes through jdtls plus the debug adapter bundles.
return {
  'mfussenegger/nvim-jdtls',
  ft = 'java',
  config = function()
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'java',
      group = vim.api.nvim_create_augroup('jdtls-debug', { clear = true }),
      callback = function()
        local data = vim.fn.stdpath 'data' .. '/mason'
        local bundles = vim.split(
          vim.fn.glob(data .. '/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar', true),
          '\n',
          { trimempty = true }
        )
        vim.list_extend(
          bundles,
          vim.split(vim.fn.glob(data .. '/packages/java-test/extension/server/*.jar', true), '\n', { trimempty = true })
        )
        local root = require('jdtls.setup').find_root { '.git', 'mvnw', 'gradlew', 'pom.xml', 'build.gradle', 'build.gradle.kts' }
        require('jdtls').start_or_attach {
          cmd = { data .. '/bin/jdtls' },
          root_dir = root or vim.fn.getcwd(),
          init_options = { bundles = bundles },
        }
      end,
    })
  end,
}
