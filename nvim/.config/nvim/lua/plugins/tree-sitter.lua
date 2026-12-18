-- nvim-treesitter (main branch)
-- main は master の全面書き直し版で、Neovim 0.12+ が対象。
-- ハイライト・折りたたみ・インクリメンタル選択 (an / in / ]n / [n) は Neovim 本体の機能で、
-- このプラグインはパーサのインストールとクエリの提供だけを担当する。
-- 遅延読み込みは非対応なので lazy = false にしている。

-- 起動時に入っていてほしいパーサ。インストール済みなら何もしない。
local ensure_installed = {
  "bash", "c", "dockerfile", "go", "gomod", "gosum", "javascript", "kdl", "latex", "llvm",
  "lua", "make", "markdown", "markdown_inline", "python", "query", "ruby", "rust", "toml",
  "tsx", "typescript", "vim", "vimdoc",
}

-- textobjects のキーマップ定義: { キー, クエリ, 説明 }
local select_maps = {
  { "ab", "@block.outer", "around block" },
  { "ib", "@block.inner", "inside block" },
  { "ac", "@class.outer", "around class" },
  { "ic", "@class.inner", "inside class" },
  { "a?", "@conditional.outer", "around conditional" },
  { "i?", "@conditional.inner", "inside conditional" },
  { "af", "@function.outer", "around function" },
  { "if", "@function.inner", "inside function" },
  { "al", "@loop.outer", "around loop" },
  { "il", "@loop.inner", "inside loop" },
  { "aa", "@parameter.outer", "around parameter" },
  { "ia", "@parameter.inner", "inside parameter" },
}

local move_maps = {
  goto_next_start = {
    { "]k", "@block.outer", "Next block start" },
    { "]f", "@function.outer", "Next function start" },
    { "]a", "@parameter.inner", "Next argument start" },
  },
  goto_next_end = {
    { "]K", "@block.outer", "Next block end" },
    { "]F", "@function.outer", "Next function end" },
    { "]A", "@parameter.inner", "Next argument end" },
  },
  goto_previous_start = {
    { "[k", "@block.outer", "Previous block start" },
    { "[f", "@function.outer", "Previous function start" },
    { "[a", "@parameter.inner", "Previous argument start" },
  },
  goto_previous_end = {
    { "[K", "@block.outer", "Previous block end" },
    { "[F", "@function.outer", "Previous function end" },
    { "[A", "@parameter.inner", "Previous argument end" },
  },
}

local swap_maps = {
  swap_next = {
    { ">K", "@block.outer", "Swap next block" },
    { ">F", "@function.outer", "Swap next function" },
    { ">A", "@parameter.inner", "Swap next argument" },
  },
  swap_previous = {
    { "<K", "@block.outer", "Swap previous block" },
    { "<F", "@function.outer", "Swap previous function" },
    { "<A", "@parameter.inner", "Swap previous argument" },
  },
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup()
      ts.install(ensure_installed)

      -- 自作の likec4 パーサ (ローカルのチェックアウトから :TSInstall likec4 で入れる)
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").likec4 = {
            install_info = { path = "~/github.com/cry999/tree-sitter-likec4" },
          }
        end,
      })

      -- Zenn 形式 ```go:path/to/main.go のコードブロック用 (queries/markdown/injections.scm から使う)
      vim.treesitter.query.add_directive("set-lang-before-colon!", function(match, _, bufnr, pred, metadata)
        local node = match[pred[2]]
        if type(node) == "table" then node = node[#node] end -- 0.12 ではノードのリストで届く
        if not node then return end
        local lang = vim.treesitter.get_node_text(node, bufnr):match("^([^:]+):")
        if lang then
          metadata["injection.language"] = lang
        end
      end, { force = true })

      -- copilot-chat バッファは markdown パーサで扱う
      vim.treesitter.language.register("markdown", { "copilot-chat" })

      -- パーサがあるファイルタイプでは tree-sitter のハイライトとインデントを有効にする
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(args)
          if vim.b[args.buf].large_buf then
            return
          end
          if not pcall(vim.treesitter.start, args.buf) then
            return -- パーサが無いファイルタイプ
          end
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    lazy = false,
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      for _, m in ipairs(select_maps) do
        vim.keymap.set({ "x", "o" }, m[1], function()
          select.select_textobject(m[2], "textobjects")
        end, { desc = m[3] })
      end

      local move = require("nvim-treesitter-textobjects.move")
      for fn, maps in pairs(move_maps) do
        for _, m in ipairs(maps) do
          vim.keymap.set({ "n", "x", "o" }, m[1], function()
            move[fn](m[2], "textobjects")
          end, { desc = m[3] })
        end
      end

      local swap = require("nvim-treesitter-textobjects.swap")
      for fn, maps in pairs(swap_maps) do
        for _, m in ipairs(maps) do
          vim.keymap.set("n", m[1], function()
            swap[fn](m[2])
          end, { desc = m[3] })
        end
      end
    end,
  },
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    lazy = false,
    init = function()
      -- 旧 nvim-treesitter モジュール方式を使わない (main には configs が無い)
      vim.g.skip_ts_context_commentstring_module = true
    end,
    opts = { enable_autocmd = true },
  },
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      opts = {
        enable_close = true,           -- Auto close tags
        enable_rename = true,          -- Auto rename pairs of tags
        enable_close_on_slash = false, -- Auto close on trailing </
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
      enable = true,
      max_lines = 3,
    },
  },
}
