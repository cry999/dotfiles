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

## Lean 4 (`lua/plugins/lean.lua`)

[lean.nvim](https://github.com/Julian/lean.nvim) で infoview（ゴール表示）・Unicode 入力・LSP をまとめて提供する。

- **前提**: `brew "elan-init"`（Brewfile）。`lean` / `lake` は elan のプロキシで、各プロジェクトの `lean-toolchain` に合わせてツールチェーンが自動で入る。`setup.sh` は既定ツールチェーン（`leanprover/lean4:stable`）が無ければ入れる
- **LSP**: `leanls` の設定は lean.nvim 同梱の `lsp/leanls.lua`。プラグインが自分で `vim.lsp.enable("leanls")` するので、`servers` リストにも `lsp/` にも追加しない（nvim-lspconfig 本体には leanls は無い）。lakefile があれば `lake serve`、無ければ `lean --server` で起動する
- **キーマップ**: `mappings = true` でバッファローカルに設定。`\i` infoview 切り替え、`\<Tab>` infoview へ移動、`\r` ファイル再起動、`\\` 記号の入力方法表示、`K` はインタラクティブ hover に上書きされる（この float は lean.nvim が border なしで開くので、`lean.lua` の config で `focus_id = "lean_hover"` の時だけ noice の hover と同じ枠・ハイライトを足している）。`gd` などは共通 LSP キーマップのまま。which-key グループは `mappings/init.lua` の `FileType lean` autocmd で登録
- **Unicode 入力**: 挿入モードで `\to` + Space/Tab → `→`（略語は VSCode 拡張と共通）。略語入力中だけ lean.nvim が `<Tab>`/`<CR>` をバッファローカルに奪い、終わると nvim-cmp のマッピングを戻す
- **Mathlib を使うときの注意**: プロジェクトで先に `lake exe cache get` を実行してビルド済み oleans を取得すること。しないと初回のファイルオープンで Mathlib 全体のビルドが走る。`import` を変えた後は `\r`（`:LeanRestartFile`）
- **確認**: `:checkhealth lean`

## Plugin Structure

Each file in `lua/plugins/` is auto-detected by Lazy.nvim. Create a new file to add a plugin.

`lua/plugins/` に置くファイルはすべて Lazy のスペックとして読まれるので、プラグイン設定から使う補助モジュールは `lua/utils/` に置く。

## noice の hover / signature help

`K` や signature help の float は noice.nvim が描画する。`lua/plugins/noice.lua` では、`Group[G]` の括弧などが conceal で消えないように 2 つ調整している。

- **`lsp.documentation.opts.lang = false`**: noice はコードブロックの ``` を取り除いて表示するので、デフォルトの `lang = "markdown"` だとコードまで markdown として解析され、`[G]` の括弧や `*T` の `*` が消える。コードと文章は noice がブロックごとにハイライトする。見出しとリスト記号の色だけは `markdown.highlights` で補っている
- **`keep_brackets_in_docs()`**: noice 専用の markdown_inline クエリから、`\[` と `[G]`（リンク先の無い参照リンク）の括弧を隠す conceal を外す。通常の markdown バッファには影響しない
- **外してよい条件**: noice 本体がコードブロックを markdown として解析しなくなり、`#offset!` を考慮するようになったら見直す（noice 7bfd942 で確認）

## Telescope プレビューの差し替え

`grep_previewer` / `qflist_previewer` を `lua/utils/telescope_previewer.lua` の実装に差し替えている（対象は live_grep、grep_string、LSP の参照一覧など）。

- **理由**: 本家の vimgrep プレビューは、該当行を中央に寄せるために `vim.cmd "norm! zz"` を実行する。プロンプトが挿入モードのまま `:normal!` が走ると一度ノーマルモードに落ち、カーソルが 1 文字左へ戻る。その結果、1 文字目を打った直後にカーソルがその文字の前へ移動し、`ab` が `ba` になる（Neovim 0.13-dev で確認）
- **差し替えの中身**: `:normal` は使わず、`nvim_win_call` と `winrestview({ topline = ... })` で表示位置だけを合わせる。それ以外は本家の `previewers.vimgrep` と同じ
- **外してよい条件**: telescope 本体が `norm! zz` をやめたら、この差し替えは削除してよい

## Key Mappings

Organized by category in `lua/mappings/` (`window`, `lsp`, `telescope`, `git`, `copilot`, `editor`, `plugins`). Uses a unified `apply_mappings` helper with which-key integration.

## Custom Filetype

`lua/filetype.lua` maps `.c4` → `likec4`

## Neovim ↔ WezTerm Integration

Bidirectional communication via WezTerm user variables:
- **`IS_NVIM`**: WezTerm detects Neovim and conditionally forwards pane navigation keys
- **`ZEN_MODE`**: Neovim's zen-mode sets this to control WezTerm UI (hide tab bar, enlarge font)
