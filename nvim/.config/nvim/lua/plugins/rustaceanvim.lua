return {
  'mrcjkb/rustaceanvim',
  version = '^8',
  lazy = false,
  init = function()
    vim.g.rustaceanvim = function()
      return {
        server = {
          capabilities = require('lsp_capabilities')(),
          default_settings = {
            ['rust-analyzer'] = {},
          },
        },
      }
    end
  end,
}
