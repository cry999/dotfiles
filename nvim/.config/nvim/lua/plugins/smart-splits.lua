return {
  "mrjones2014/smart-splits.nvim",
  opts = {
    ignored_filetypes = { "nofile", "quickfix", "qf", "prompt" },
    ignored_buftypes = { "nofile" },
    move = {
      at_edge = function(ctx)
        vim.system {
          'rex',
          'do',
          'pane.focus',
          'direction=' .. ctx.direction,
        }
      end,
    },
  },
}
