local M = {
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      workspace = {
        checkThirdParty = false,
        -- 全プラグインを library に入れると lua_ls が全部を解析してメモリを大量に使うので、
        -- Neovim 本体の API と luv の型定義だけに絞る
        library = { vim.env.VIMRUNTIME, "${3rd}/luv/library" },
      },
      telemetry = {
        enable = false,
      },
      hint = {
        enable = true,
      },
    },
  },
}
return M
