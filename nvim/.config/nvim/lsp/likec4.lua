-- Mason にないサーバー。likec4-lsp は別途インストールしておく
return {
  cmd = { "likec4-lsp", "--stdio" },
  filetypes = { "likec4", "c4" },
  root_markers = { ".git" },
}
