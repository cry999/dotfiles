--!strict
-- OmniWM の設定。設定画面やレイアウト切替がここへ書き戻すので、値はリテラルで書く。
-- キーバインドは init.luau 側にまとめている。

local settings: OmniWMSettings = {
    general = {
        defaultLayoutType = "dwindle", -- aerospace の tiles に近い BSP
        ipcEnabled = true, -- omniwmctl コマンドを使えるようにする
    },
    focus = {
        moveMouseToFocusedWindow = true, -- on-focus-changed = move-mouse window-lazy-center
        crossesMonitorAtEdge = true, -- focus --boundaries all-monitors-outer-frame
        moveCrossesMonitorAtEdge = false,
        followsWindowToMonitor = false, -- move-node-to-workspace は追従しない
    },
    gaps = {
        size = 20,
        -- outer.top は画面の物理上端が基準 (メニューバー分は差し引かれる)。
        -- バーは自分で領域を予約するので、ここでは小さくして実機で詰める。
        outer = { left = 10, right = 10, top = 10, bottom = 10 },
    },
    dwindle = { resizeStepPercent = 5 },
    borders = {
        enabled = true,
        width = 5, -- OmniWM は外側の幅。borders の width=10 と見比べて調整する
        color = { red = 0.886, green = 0.886, blue = 0.890, alpha = 0.75 }, -- 0xc0e2e2e3
        -- 非アクティブ枠は無いので、代わりに他ウィンドウを少し暗くする
        inactiveWindowDimming = { enabled = true, direction = "dark", strength = 0.05 },
    },
    workspaceBar = { enabled = true },
    -- OmniWM の既定ショートカットのうち、init.luau と重ならないものだけを残す。
    -- hotkeys を書くと、ここに無い操作は未割り当てになる (上書き通知が出なくなる)。
    hotkeys = {
        { id = "workspaceBackAndForth", binding = "Control+Option+Tab" },
        { id = "focus.left", binding = "Option+Left Arrow" },
        { id = "focus.down", binding = "Option+Down Arrow" },
        { id = "focus.up", binding = "Option+Up Arrow" },
        { id = "focus.right", binding = "Option+Right Arrow" },
        { id = "moveWindowToWorkspaceUp", binding = "Control+Option+Shift+Up Arrow" },
        { id = "moveWindowToWorkspaceDown", binding = "Control+Option+Shift+Down Arrow" },
        { id = "moveColumnToWorkspaceUp", binding = "Control+Option+Shift+Page Up" },
        { id = "moveColumnToWorkspaceDown", binding = "Control+Option+Shift+Page Down" },
        { id = "move.left", binding = "Option+Shift+Left Arrow" },
        { id = "move.down", binding = "Option+Shift+Down Arrow" },
        { id = "move.up", binding = "Option+Shift+Up Arrow" },
        { id = "move.right", binding = "Option+Shift+Right Arrow" },
        { id = "focusMonitorNext", binding = "Control+Command+Tab" },
        { id = "focusMonitorLast", binding = "Control+Command+Grave" },
        { id = "toggleFullscreen", binding = "Option+Return" },
        { id = "moveColumn.left", binding = "Control+Option+Shift+Left Arrow" },
        { id = "moveColumn.right", binding = "Control+Option+Shift+Right Arrow" },
        { id = "moveColumnToFirst", binding = "Control+Option+Home" },
        { id = "moveColumnToLast", binding = "Control+Option+End" },
        { id = "toggleColumnTabbed", binding = "Option+T" },
        { id = "focusColumnFirst", binding = "Option+Home" },
        { id = "focusColumnLast", binding = "Option+End" },
        { id = "focusColumn.0", binding = "Control+Option+1" },
        { id = "focusColumn.1", binding = "Control+Option+2" },
        { id = "focusColumn.2", binding = "Control+Option+3" },
        { id = "focusColumn.3", binding = "Control+Option+4" },
        { id = "focusColumn.4", binding = "Control+Option+5" },
        { id = "focusColumn.5", binding = "Control+Option+6" },
        { id = "focusColumn.6", binding = "Control+Option+7" },
        { id = "focusColumn.7", binding = "Control+Option+8" },
        { id = "focusColumn.8", binding = "Control+Option+9" },
        { id = "cycleSizeForward", binding = "Option+Period" },
        { id = "toggleContainerFullPrimarySpan", binding = "Option+Shift+F" },
        { id = "expandContainerToAvailablePrimarySpan", binding = "Control+Option+F" },
        { id = "resetWindowSecondarySpan", binding = "Control+Option+R" },
        { id = "resizeContainerPrimarySpan.shrink", binding = "Option+Minus" },
        { id = "balanceSizes", binding = "Option+Shift+B" },
        { id = "undo", binding = "Option+Command+Z" },
        { id = "redo", binding = "Option+Shift+Command+Z" },
        { id = "openCommandPalette", binding = "Control+Option+Space" },
        { id = "raiseAllFloatingWindows", binding = "Option+Shift+R" },
        { id = "openMenuAnywhere", binding = "Control+Option+M" },
        { id = "toggleQuakeTerminal", binding = "Option+Grave" },
        { id = "toggleOverview", binding = "Option+Shift+O" },
    },
    -- aerospace: [workspace-to-monitor-force-assignment] 6-10 = secondary
    -- レイアウト切替 (Option+,) は OmniWM が layoutType をここへ書き戻す。
    -- ループなどで計算した値だと書き戻せずエラーになるので、展開して書いておく。id は変えない。
    workspaces = {
        {
            id = "A0000000-0000-4000-8000-000000000001",
            name = "1",
            layoutType = "default",
            monitorAssignment = { type = "main" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000002",
            name = "2",
            layoutType = "default",
            monitorAssignment = { type = "main" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000003",
            name = "3",
            layoutType = "default",
            monitorAssignment = { type = "main" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000004",
            name = "4",
            layoutType = "default",
            monitorAssignment = { type = "main" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000005",
            name = "5",
            layoutType = "default",
            monitorAssignment = { type = "main" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000006",
            name = "6",
            layoutType = "default",
            monitorAssignment = { type = "secondary" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000007",
            name = "7",
            layoutType = "default",
            monitorAssignment = { type = "secondary" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000008",
            name = "8",
            layoutType = "default",
            monitorAssignment = { type = "secondary" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000009",
            name = "9",
            layoutType = "default",
            monitorAssignment = { type = "secondary" },
        },
        {
            id = "A0000000-0000-4000-8000-000000000010",
            name = "10",
            layoutType = "default",
            monitorAssignment = { type = "secondary" },
        },
    },
}

return settings
