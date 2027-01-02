local icons = require("icons")

-- noice が文章部分のハイライトに使う markdown_inline のクエリから、括弧を消す conceal を外す。
-- noice だけが持つキャッシュを差し替えるので、通常の markdown バッファには影響しない。
-- - `\[`: noice は #offset! を無視するため、`\` だけでなく `[` まで隠れる（`Group\[G]` → `GroupG]`）。
--   `\` は noice の conceal_escape_characters が別に隠すので、ここでは不要
-- - `[G]`: リンク先の無い参照リンクとみなされ、括弧が隠れる（`arr[i]` → `arri`）
local function keep_brackets_in_docs()
  local files = vim.treesitter.query.get_files("markdown_inline", "highlights")
  local source = {}
  for _, file in ipairs(files) do
    table.insert(source, table.concat(vim.fn.readfile(file), "\n"))
  end
  local text = table.concat(source, "\n")
      :gsub('%(%(backslash_escape%) @conceal.-%(#set! conceal ""%)%)', "")
      :gsub('%(shortcut_link%s+%[.-%] @markup%.link%s+%(#set! conceal ""%)%)', "")
  local ok, query = pcall(vim.treesitter.query.parse, "markdown_inline", text)
  if ok then
    require("noice.text.treesitter").queries.markdown_inline = query
  end
end

return {
  "folke/noice.nvim",
  event = "VeryLazy",
  config = function(_, opts)
    require("noice").setup(opts)
    keep_brackets_in_docs()
  end,
  opts = {
    cmdline = {
      enabled = true,         -- enables the Noice cmdline UI
      view = "cmdline_popup", -- view for rendering the cmdline. Change to `cmdline` to get a classic cmdline at the bottom
      -- global options for the cmdline. See section on views
      opts = {
        position = { row = "10%", col = "50%" },
      },
      format = {
        -- conceal: (default=true) This will hide the text in the cmdline that matches the pattern.
        -- view: (default is cmdline view)
        -- opts: any options passed to the view
        -- icon_hl_group: optional hl_group for the icon
        -- title: set to anything or empty string to hide
        cmdline = { pattern = "^:", icon = "", lang = "vim" },
        search_down = { kind = "search", pattern = "^/", icon = icons.Search .. " ", lang = "regex" },
        search_up = { kind = "search", pattern = "^%?", icon = icons.Search .. " ", lang = "regex" },
        filter = { pattern = "^:%s*!", icon = "$", lang = "bash" },
        lua = { pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" }, icon = "", lang = "lua" },
        help = { pattern = "^:%s*he?l?p?%s+", icon = icons.Help },
        copilot = { pattern = "^:%s*CopilotChat%s+", icon = icons.Copilot },
        cc = { pattern = "^:%s*CC%s+", icon = icons.Copilot },
        input = {}, -- Used by input()
        -- lua = false, -- to disable a format, set to `false`
      },
    },
    messages = {
      -- NOTE: If you enable messages, then the cmdline is enabled automatically.
      -- This is a current Neovim limitation.
      enabled = true,            -- enables the Noice messages UI
      view = "notify",           -- default view for messages
      view_error = "notify",     -- view for errors
      view_warn = "notify",      -- view for warnings
      view_history = "messages", -- view for :messages
      view_search = false,       -- view for search count messages. Set to `false` to disable
    },
    popupmenu = {
      enabled = true,  -- enables the Noice popupmenu UI
      ---@type 'nui'|'cmp'
      backend = "nui", -- backend to use to show regular cmdline completions
      -- Icons for completion item kinds (see defaults at noice.config.icons.kinds)
      kind_icons = {}, -- set to `false` to disable icons
    },
    -- default options for require('noice').redirect
    -- see the section on Command Redirection
    redirect = {
      view = "popup",
      filter = { event = "msg_show" },
    },
    -- You can add any custom commands below that will be available with `:Noice command`
    commands = {
      history = {
        -- options for the message history that you get with `:Noice`
        view = "split",
        opts = { enter = true, format = "details" },
        filter = {
          any = {
            { event = "notify" },
            { error = true },
            { warning = true },
            { event = "msg_show", kind = { "" } },
            { event = "lsp",      kind = "message" },
          },
        },
      },
      -- :Noice last
      last = {
        view = "popup",
        opts = { enter = true, format = "details" },
        filter = {
          any = {
            { event = "notify" },
            { error = true },
            { warning = true },
            { event = "msg_show", kind = { "" } },
            { event = "lsp",      kind = "message" },
          },
        },
        filter_opts = { count = 1 },
      },
      -- :Noice errors
      errors = {
        -- options for the message history that you get with `:Noice`
        view = "popup",
        opts = { enter = true, format = "details" },
        filter = { error = true },
        filter_opts = { reverse = true },
      },
    },
    notify = {
      -- Noice can be used as `vim.notify` so you can route any notification like other messages
      -- Notification messages have their level and other properties set.
      -- event is always "notify" and kind can be any log level as a string
      -- The default routes will forward notifications to nvim-notify
      -- Benefit of using Noice for this is the routing and consistent history view
      enabled = true,
      view = "notify",
    },
    lsp = {
      progress = {
        enabled = true,
        -- Lsp Progress is formatted using the builtins for lsp_progress. See config.format.builtin
        -- See the section on formatting for more details on how to customize.
        format = "lsp_progress",
        format_done = "lsp_progress_done",
        throttle = 1000 / 30, -- frequency to update lsp progress message
        view = "mini",
      },
      override = {
        -- override the default lsp markdown formatter with Noice
        ["vim.lsp.util.convert_input_to_markdown_lines"] = false,
        -- override the lsp markdown formatter with Noice
        ["vim.lsp.util.stylize_markdown"] = false,
        -- override cmp documentation with Noice (needs the other options to work)
        ["cmp.entry.get_documentation"] = false,
      },
      hover = {
        enabled = true,
        silent = false,                -- set to true to not show a message if hover is not available
        view = nil,                    -- when nil, use defaults from documentation
        opts = { border = "rounded" }, -- merged with defaults from documentation
      },
      signature = {
        enabled = true,
        auto_open = {
          enabled = true,
          trigger = true,              -- Automatically show signature help when typing a trigger character from the LSP
          luasnip = true,              -- Will open signature help when jumping to Luasnip insert nodes
          throttle = 50,               -- Debounce lsp signature help request by 50ms
        },
        view = nil,                    -- when nil, use defaults from documentation
        opts = { border = "rounded" }, -- merged with defaults from documentation
      },
      message = {
        -- Messages shown by lsp servers
        enabled = true,
        view = "notify",
        opts = { border = "rounded" },
      },
      -- defaults for hover and signature help
      documentation = {
        view = "hover",
        opts = {
          -- バッファ全体を markdown として解析させない（デフォルトは "markdown"）。
          -- noice は ``` の行を取り除いてコードを表示するので、解析させるとコードまで
          -- markdown 扱いになり、`Group[G]` の [] や `*T` の * が conceal で消える。
          -- コードと文章のハイライトは、これが無くても noice がブロックごとに付ける
          lang = false,
          replace = true,
          render = "plain",
          format = { "{message}" },
          win_options = { concealcursor = "nvic", conceallevel = 3 },
        },
      },
    },
    markdown = {
      hover = {
        ["|(%S-)|"] = vim.cmd.help, -- vim help links
        -- ["%[.-%]%((%S-)%)"] = require("noice.util").open, -- markdown links
      },
      highlights = {
        ["|%S-|"] = "@text.reference",
        ["@%S+"] = "@parameter",
        ["^%s*(Parameters:)"] = "@text.title",
        ["^%s*(Return:)"] = "@text.title",
        ["^%s*(See also:)"] = "@text.title",
        ["{%S-}"] = "@parameter",
        -- 見出しとリスト記号は、上の `lang = false` で付かなくなる分をここで補う
        ["^#+ .*"] = "@markup.heading.markdown",
        ["^%s*[-*+] "] = "@markup.list.markdown",
      },
    },
    health = {
      checker = true, -- Disable if you don't want health checks to run
    },
    smart_move = {
      -- noice tries to move out of the way of existing floating windows.
      enabled = true, -- you can disable this behaviour here
      -- add any filetypes here, that shouldn't trigger smart move.
      excluded_filetypes = { "cmp_menu", "cmp_docs", "notify" },
    },
    presets = {
      -- you can enable a preset by setting it to true, or a table that will override the preset config
      -- you can also add custom presets that you can enable/disable with enabled=true
      bottom_search = false,         -- use a classic bottom cmdline for search
      command_palette = false,       -- position the cmdline and popupmenu together
      long_message_to_split = false, -- long messages will be sent to a split
      inc_rename = false,            -- enables an input dialog for inc-rename.nvim
      lsp_doc_border = false,        -- add a border to hover docs and signature help
    },
    throttle = 1000 / 30,            -- how frequently does Noice need to check for ui updates? This has no effect when in blocking mode.
    views = {}, ---@see section on views
    routes = {},                     --- @see section on routes
    status = {},                     --- @see section on statusline components
    format = {},                     --- @see section on formatting
  },
  dependencies = {
    -- if you lazy-load any plugin below, make sure to add proper `module="..."` entries
    "MunifTanjim/nui.nvim",
    -- OPTIONAL:
    --   `nvim-notify` is only needed, if you want to use the notification view.
    --   If not available, we use `mini` as the fallback
    {
      "rcarriga/nvim-notify",
      init = function()
        -- make sure to set `vim.notify` to `nvim-notify`
        vim.notify = require("notify")
      end,
      opts = {
        background_colour = "NotifyBackground",
        fps = 30,
        icons = {
          DEBUG = "",
          ERROR = "",
          INFO = "",
          TRACE = "✎",
          WARN = ""
        },
        level = 2,
        minimum_width = 50,
        max_width = 50,
        -- render = "wrapped-compact",
        stages = "fade_in_slide_out",
        time_formats = {
          notification = "%T",
          notification_history = "%FT%T"
        },
        timeout = 1000,
        top_down = false,
      },
    }
  },
}
