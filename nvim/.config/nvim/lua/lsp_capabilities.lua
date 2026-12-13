-- 全 LSP 共通の capabilities を作る（nvim-lspconfig.lua と rustaceanvim.lua から使う）
return function()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  -- 折りたたみ範囲は行単位で受け取る
  capabilities.textDocument.foldingRange = {
    dynamicRegistration = false,
    lineFoldingOnly = true,
  }
  capabilities.workspace.didChangeWatchedFiles = {
    dynamicRegistration = true,
  }

  local ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
  if ok then
    capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
  end
  return capabilities
end
