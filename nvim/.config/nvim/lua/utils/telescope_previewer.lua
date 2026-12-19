-- Telescope の vimgrep/qflist プレビュー（live_grep, grep_string, lsp_references 等）の差し替え。
--
-- 本家の previewers.vimgrep は該当行を中央に寄せるため `vim.cmd "norm! zz"` を実行する。
-- プロンプトが挿入モードのまま `:normal!` が走ると一度ノーマルモードに落ち、
-- <Esc> と同様にカーソルが 1 文字左へ戻る（Neovim 0.13-dev で確認）。
-- その結果、1 文字目を打った直後にカーソルがその文字の前へ移動し "ab" が "ba" になる。
-- ここでは :normal を使わず winrestview で表示位置だけを合わせる。
local M = {}

local api = vim.api
local ns = api.nvim_create_namespace("telescope.previewers")

--- プレビューウィンドウで line（1 始まり）を中央に表示する。モードは変えない。
local function center(winid, line)
  if not (winid and api.nvim_win_is_valid(winid)) then
    return
  end
  api.nvim_win_call(winid, function()
    local topline = math.max(1, line - math.floor(api.nvim_win_get_height(0) / 2))
    vim.fn.winrestview({ topline = topline })
  end)
end

local function jump_to_line(self, bufnr, entry)
  pcall(api.nvim_buf_clear_namespace, bufnr, ns, 0, -1)
  if not (entry.lnum and entry.lnum > 0) then
    return
  end

  local lnum, lnend = entry.lnum - 1, (entry.lnend or entry.lnum) - 1
  local col, colend = 0, -1
  if entry.col and entry.colend then
    col, colend = entry.col - 1, entry.colend - 1
  end
  for i = lnum, lnend do
    pcall(
      vim.hl.range,
      bufnr,
      ns,
      "TelescopePreviewLine",
      { i, i == lnum and col or 0 },
      { i, i == lnend and colend or -1 }
    )
  end

  local middle = math.floor(lnum + (lnend - lnum) / 2) + 1
  pcall(api.nvim_win_set_cursor, self.state.winid, { middle, 0 })
  center(self.state.winid, middle)
end

--- previewers.vimgrep と同じ振る舞いで、中央寄せだけを差し替えたもの。
function M.vimgrep(opts)
  opts = opts or {}
  local previewers = require("telescope.previewers")
  local from_entry = require("telescope.from_entry")
  local conf = require("telescope.config").values
  local Path = require("plenary.path")
  local cwd = opts.cwd or vim.uv.cwd()

  return previewers.new_buffer_previewer({
    title = "Grep Preview",
    dyn_title = function(_, entry)
      return Path:new(from_entry.path(entry, false, false)):normalize(cwd)
    end,
    get_buffer_by_name = function(_, entry)
      return from_entry.path(entry, false, false)
    end,
    define_preview = function(self, entry)
      -- builtin.buffers: パスを持たない端末バッファ等はバッファ内容をそのまま写す
      local has_buftype = entry.bufnr
          and api.nvim_buf_is_valid(entry.bufnr)
          and vim.bo[entry.bufnr].buftype ~= ""
        or false
      local p
      if not has_buftype then
        p = from_entry.path(entry, true, false)
        if p == nil or p == "" then
          return
        end
      end

      if entry.bufnr and (p == "[No Name]" or has_buftype) then
        local lines = api.nvim_buf_get_lines(entry.bufnr, 0, -1, false)
        api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
        vim.schedule(function()
          jump_to_line(self, self.state.bufnr, entry)
        end)
      else
        conf.buffer_previewer_maker(p, self.state.bufnr, {
          bufname = self.state.bufname,
          winid = self.state.winid,
          preview = opts.preview,
          callback = function(bufnr)
            jump_to_line(self, bufnr, entry)
          end,
          file_encoding = opts.file_encoding,
        })
      end
    end,
  })
end

return M
