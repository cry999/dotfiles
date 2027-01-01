--!strict
-- OmniWM のキーバインド。以前の AeroSpace の割り当てを引き継いでいる。
-- ここの割り当ては、重複する既定ショートカットより優先される。
local wm = omniwm
local cmd = wm.cmd

type Direction = "left" | "right" | "up" | "down"
local vim: { { key: string, dir: Direction } } = {
    { key = "H", dir = "left" },
    { key = "J", dir = "down" },
    { key = "K", dir = "up" },
    { key = "L", dir = "right" },
}

-- main -----------------------------------------------------------------
for _, v in vim do
    wm.keymap.set("Option+" .. v.key, cmd.focus(v.dir))
    -- Dwindle の move はタブ化なので、aerospace の move に近い「入れ替え」を使う
    wm.keymap.set("Option+Shift+" .. v.key, cmd.moveColumn(v.dir))
end

for n = 1, 10 do
    local key = tostring(n % 10) -- 10 は 0 キー
    wm.keymap.set("Option+" .. key, cmd.switchWorkspace("anywhere", n))
    wm.keymap.set("Option+Shift+" .. key, cmd.moveToWorkspace(n))
end

wm.keymap.set("Option+F", cmd.toggleFullscreen())
wm.keymap.set("Option+Equal", cmd.balanceSizes())
wm.keymap.set("Option+Shift+Minus", cmd.resizeFocused("shrink"))
wm.keymap.set("Option+Shift+Equal", cmd.resizeFocused("grow"))
wm.keymap.set("Option+Tab", cmd.switchWorkspace("back-and-forth"))
wm.keymap.set("Option+Comma", cmd.toggleWorkspaceLayout()) -- accordion の代わりに Niri と切替

-- move-workspace-to-monitor --wrap-around next (左右に並んだ 2 枚を想定)
wm.keymap.set("Option+Shift+Tab", function(ctx: ConfigContext)
    local name = ctx.workspace
    local monitors = ctx.monitors
    if not name or not monitors or #monitors < 2 then
        return
    end
    for _, ws in ctx.workspaces or {} do
        if ws.name == name then
            local dir: Direction = if ws.monitor == monitors[1].id then "right" else "left"
            wm.dispatch("workspace", "move-to-monitor", { id = ws.id }, dir, { force = true })
            return
        end
    end
end, { reads = { "workspaces", "monitors" } })

-- resize モード ----------------------------------------------------------
wm.keymap.set("Option+R", wm.keymap.mode("resize"))
local function resizeKey(key: string, action: ConfigAction)
    wm.keymap.set(key, action, { mode = "resize", repeatWhileHeld = true })
end
resizeKey("H", cmd.resize("horizontal", "shrink"))
resizeKey("L", cmd.resize("horizontal", "grow"))
resizeKey("J", cmd.resize("vertical", "grow"))
resizeKey("K", cmd.resize("vertical", "shrink"))
wm.keymap.set("Return", cmd.exitKeyboardMode(), { mode = "resize" })
wm.keymap.set("Control+Left Bracket", cmd.exitKeyboardMode(), { mode = "resize" })

-- monitor モード (方向指定のフォーカスは無いので前後で代用) -------------------
wm.keymap.set("Option+M", wm.keymap.mode("monitor", { oneShot = true }))
for _, key in { "H", "K" } do
    wm.keymap.set(key, cmd.focusMonitor("prev"), { mode = "monitor" })
end
for _, key in { "J", "L" } do
    wm.keymap.set(key, cmd.focusMonitor("next"), { mode = "monitor" })
end

-- service モード ---------------------------------------------------------
-- reload-config は不要 (保存で自動再読込)。flatten-workspace-tree は該当なし。
wm.keymap.set("Option+Shift+Semicolon", wm.keymap.mode("service", { oneShot = true }))
wm.keymap.set("F", cmd.toggleFocusedWindowFloating(), { mode = "service" })
wm.keymap.set("R", cmd.balanceSizes(), { mode = "service" })
for _, v in vim do
    -- join-with の代わり: 隣のタイルとタブグループにする / 取り出す。
    -- 同じスクリプト内でグローバルと重なるキーはモードに置けないので、修飾キーなしにする
    wm.keymap.set(v.key, cmd.move(v.dir), { mode = "service" })
end
wm.keymap.set("Delete", function(ctx: ConfigContext)
    for _, window in ctx.workspaceWindows or {} do
        if window.id ~= ctx.windowId then
            wm.dispatch("window", "close", window.id)
        end
    end
end, { mode = "service", reads = { "workspaceWindows" } })
