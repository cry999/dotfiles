# Neovim Configuration (`nvim/.config/nvim/`)

## Initialization Order

`init.lua`: `options` → Lazy.nvim bootstrap → `plugins/` auto-scan → `autocmds` → `mappings` → `filetype`

## LSP Setup Pattern — Critical

Neovim 0.11+ の `vim.lsp.config` / `vim.lsp.enable` 方式。

- **サーバーごとの設定**: トップレベルの `lsp/<server>.lua`（`nvim/.config/nvim/lsp/`）に `return { ... }` で書く。Neovim が runtimepath から自動で読み込み、nvim-lspconfig 同梱の既定設定にマージする
- **起動対象**: `lua/plugins/nvim-lspconfig.lua` の `servers` リストが、mason-lspconfig の `ensure_installed` と `automatic_enable` の両方を決める。新しいサーバーはこのリストに追加する
- **共通設定**: capabilities は `lua/lsp_capabilities.lua` で作り、`vim.lsp.config("*", ...)` で全サーバーに適用する（rustaceanvim も同じ関数を使う）
- **Mason にないサーバー**（`likec4`）: `lsp/likec4.lua` を置き、`nvim-lspconfig.lua` の config で `vim.lsp.enable("likec4")` する
- **rust-analyzer** は rustaceanvim が管理する（`servers` に入れない）
- inlay hint は `autocmds.lua` の `LspAttach`（`LSPInlayHintEnable`）で全サーバー共通に有効化している。サーバー個別の `on_attach` で重ねて有効化しない

**落とし穴**: mason-lspconfig v2 では `handlers` が廃止されており、書いても無視される。また `automatic_enable` の既定値は `true` で、Mason にインストール済みのサーバーを**すべて**起動してしまう。必ず明示リストを渡すこと。`lspconfig[server].setup()` / `lspconfig.configs` も旧 API なので使わない。

## Plugin Structure

Each file in `lua/plugins/` is auto-detected by Lazy.nvim. Create a new file to add a plugin.

## Key Mappings

Organized by category in `lua/mappings/` (`window`, `lsp`, `telescope`, `git`, `copilot`, `editor`, `plugins`). Uses a unified `apply_mappings` helper with which-key integration.

## Custom Filetype

`lua/filetype.lua` maps `.c4` → `likec4`

## Neovim ↔ WezTerm Integration

Bidirectional communication via WezTerm user variables:
- **`IS_NVIM`**: WezTerm detects Neovim and conditionally forwards pane navigation keys
- **`ZEN_MODE`**: Neovim's zen-mode sets this to control WezTerm UI (hide tab bar, enlarge font)
