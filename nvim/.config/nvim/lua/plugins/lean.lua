-- lean.nvim: Lean 4 のサポート（infoview、Unicode 入力、LSP）
--
-- LSP について:
-- - leanls の設定は lean.nvim 自身が `lsp/leanls.lua` として同梱しており、
--   プラグイン読み込み時に `vim.lsp.enable("leanls")` まで行う（vim.lsp.config 方式）
-- - そのため nvim-lspconfig.lua の `servers` には入れない（Mason にもない）
-- - capabilities は nvim-lspconfig.lua の `vim.lsp.config("*", ...)` が自動でマージされる
-- - サーバー本体（lean / lake）は elan が管理する。Homebrew の `elan-init` を入れること
--
-- キーマップ（`mappings = true` でバッファローカルに設定される。<LocalLeader> は `\`）:
-- - `\i` infoview の表示切り替え / `\<Tab>` infoview へ移動 / `\r` ファイルを再起動
-- - `\\` カーソル下の記号の入力方法を表示 / `K` インタラクティブな hover
-- - 定義ジャンプ等は共通の LSP キーマップ（`gd` など）をそのまま使う
-- which-key のグループ登録は mappings/init.lua の FileType lean autocmd で行う
return {
  "Julian/lean.nvim",
  event = { "BufReadPre *.lean", "BufNewFile *.lean" },

  dependencies = {
    -- `:Telescope loogle`（Mathlib の定理検索）と `:Telescope lean_abbreviations` を有効化
    "nvim-telescope/telescope.nvim",
  },

  init = function()
    ---@type lean.Config
    vim.g.lean_config = {
      mappings = true,

      -- Unicode 入力: `\to` + Space/Tab → `→`、`\a` → `α` など（VSCode 拡張と同じ略語）
      abbreviations = {
        leader = "\\",
      },

      infoview = {
        autoopen = true,
        -- 画面の縦横比で縦/横分割を自動で選ぶ
        orientation = "auto",
        width = 1 / 3,
        height = 1 / 3,
      },
    }
  end,
}
