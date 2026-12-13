-- LSP の設定方針
-- - サーバーごとの設定は lsp/<server>.lua に置く（Neovim 0.11+ の vim.lsp.config 方式。自動で読み込まれる）
-- - 起動するのは下の `servers` に書いたものだけ。Mason に入っていても、ここに無ければ起動しない
-- - Mason に無いサーバー（likec4）は vim.lsp.enable() で個別に有効化する
-- - rust-analyzer は rustaceanvim が管理する
local icons = require("icons")

-- Mason でインストールし、自動で有効化するサーバー
local servers = {
  "basedpyright",
  "ruff",
  "lua_ls",
  "gopls",
  "ts_ls",
  "bashls",
  "markdown_oxide",
}

return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "hrsh7th/cmp-nvim-lsp" },
      {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim" },
        opts = {
          ensure_installed = servers,
          -- v2 は既定でインストール済みの全サーバーを有効化するので、明示したものだけにする
          automatic_enable = servers,
        },
      },
      { "SmiteshP/nvim-navic" },
    },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("lsp_capabilities")(),
      })

      vim.lsp.enable("likec4")

      vim.diagnostic.config({
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = icons.DiagnosticError,
            [vim.diagnostic.severity.INFO] = icons.DiagnosticHint,
            [vim.diagnostic.severity.HINT] = icons.DiagnosticHint,
            [vim.diagnostic.severity.WARN] = icons.DiagnosticWarn,
          },
        },
        float = {
          style = "minimal",
          -- border values:
          -- - "none": No border.
          -- - "single": A single line box.
          -- - "double": A double line box.
          -- - "rounded": Like "single", but with rounded corners ("╭" etc.).
          -- - "solid": Adds padding by a single whitespace cell.
          -- - "shadow": A drop shadow effect by blending with the background.
          border = "double",
          -- source = "if_many", -- Or "if_many"
        },
      })

      -- Enable rounded borders in :LspInfo window.
      require("lspconfig.ui.windows").default_options.border = "rounded"
    end,
  },
}
