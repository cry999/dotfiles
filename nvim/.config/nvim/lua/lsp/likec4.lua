local util = require('lspconfig.util')

return {
  cmd = { 'likec4-lsp', '--stdio' },
  filetypes = { 'likec4', 'c4' },
  root_dir = util.root_pattern('.git'),
}
