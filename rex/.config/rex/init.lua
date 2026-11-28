-- local keys = require('keys')
local OPT = 'cmd' .. '+'
local CTRL = 'ctrl' .. '+'
local LEADER = CTRL .. 't' .. '>'

rex.bind(LEADER .. 'r', 'client.config.reload')
rex.bind(CTRL .. '[', 'pane.send_key', { key = 'esc' })

rex.bind(LEADER .. '[tab]', 'client.sidebar.toggle')

rex.bind(LEADER .. 'c', 'client.tab.new')
rex.bind(OPT .. 'w', 'pane.close')

rex.bind(LEADER .. 's', 'pane.split.auto')
rex.bind(LEADER .. 'f', 'pane.new_floating')
rex.bind(LEADER .. 'm', 'pane.minimize_floating')
rex.bind(LEADER .. 'z', 'pane.zoom')

-- [[ TODO: support for nvim ]]
for i = 1, 9 do
  rex.bind(LEADER .. i, 'client.tab.goto', { index = i })
end

local TERMINAL = 'com.superlogical.terminal'

local function is_vim(block_id)
  local p = rex.block.call(TERMINAL, 'process', { block_id = block_id })
  return p and p.foreground and tostring(p.foreground.name):match('n?vim') ~= nil
end

rex.action {
  name = 'focus_pane',
  title = 'Focus behavior that takes vim into account',
  args = { direction = 'string' },
  run = function(ctx, args)
    if is_vim(ctx.block_id) then
      local key = ({ up = 'k', down = 'j', left = 'h', right = 'l' })[args.direction]
      rex.client.queue('pane.send_key', { key = CTRL .. key })
    else
      rex.client.queue('pane.focus', { direction = args.direction })
    end
  end
}

rex.bind(CTRL .. 'l', 'focus_pane', { direction = 'right' })
rex.bind(CTRL .. 'h', 'focus_pane', { direction = 'left' })
rex.bind(CTRL .. 'j', 'focus_pane', { direction = 'down' })
rex.bind(CTRL .. 'k', 'focus_pane', { direction = 'up' })

rex.action {
  name = 'test',
  title = 'Test Action',
  run = function(_, _)
    rex.log('error', 'ERROR')
  end
}

---@class Mode
---@field name string
local Mode = {}
Mode.__index = Mode

---Mode:new
---@param name string
---@return Mode
function Mode.new(name)
  local self = setmetatable({}, Mode)
  self.name = name
  return self
end

---Mode:bind
---@param keys string
---@param action rex.ActionName
---@param args? table<string, any>
function Mode:bind(keys, action, args)
  rex.bind(self.name .. '/' .. keys, action, args)
end

---@param mode string
---@param keys string
---@param fn fun(m: Mode)
local function define_mode(mode, keys, fn)
  local m = Mode.new(mode)
  rex.mode(mode, {})
  rex.bind(keys, 'client.mode.enter', {
    name = mode,
  })
  fn(m)
  m:bind(CTRL .. '[', 'client.mode.exit')
  m:bind('q', 'client.mode.exit')
end

define_mode('scroll', LEADER .. '[', function(m)
  m:bind(CTRL .. 'u', 'client.scroll.page_up')
  m:bind(CTRL .. 'd', 'client.scroll.page_down')
  m:bind('shift+[', 'client.prompt.previous')
  m:bind('shift+]', 'client.prompt.next')
end)

define_mode('window', LEADER .. 'w', function(m)
  m:bind('h', 'pane.move.left')
  m:bind('j', 'pane.move.down')
  m:bind('k', 'pane.move.up')
  m:bind('l', 'pane.move.right')
end)


--[[
NAME                                 TITLE                            ARGS
client.window.new                    New Window
client.window.close                  Close Window
client.window.fullscreen.toggle      Toggle Full Screen
client.close                         Close
client.palette.toggle                Command Palette…
client.settings                      Settings…
client.diagnostics                   Rex Diagnostics
client.onboarding                    Open Onboarding Session…
client.permissions                   Grant System Permissions…
client.visibility.toggle             Toggle Visibility
client.version.copy                  Copy Version Info
client.debug.copy                    Copy Debug Info
client.pair_device                   Pair Device with QR Code…
client.update.accept                 Install Update
client.update.accept_when_idle       Relaunch when Idle
client.update.check                  Check for Updates in Background
client.update.status                 Report Update Status
client.update.install                Install Update and Relaunch
client.update.set_automation         Set Update Automation            level
client.update.set_channel            Set Update Channel               channel
client.notice.dismiss                Dismiss Notice
client.shortcuts.edit                Change Shortcut…
client.agents.setup                  Install Rex for Agents
client.server.restart                Restart Server…
session.new                          New Session
session.switch                       Change Session…
session.select                       Go to Session                    session_id, window_id?
session.next                         Next Session
session.previous                     Previous Session
session.rename                       Rename Session
session.close                        Close Session
session.refresh                      Refresh Sessions
session.open_on_web                  Open Session on Web…
session.collapse                     Collapse Session                 session_id?
session.expand                       Expand Session                   session_id?
session.collapse_others              Collapse Other Sessions          session_id?
client.host.switch                   Switch Host
client.host.add                      Add Remote Host…
client.host.remove                   Remove Host…
client.tab.new                       New Tab
client.tab.close                     Close Tab
client.tab.close_others              Close Other Tabs
client.tab.rename                    Rename Tab
client.tab.next                      Show Next Tab
client.tab.previous                  Show Previous Tab
client.tab.goto                      Go to Tab                        index
client.tab.move                      Move Tab                         direction
client.tab.move.backward             Move Tab Backward
client.tab.move.forward              Move Tab Forward
client.tab.move_to_new_window        Move Tab to New Window
pane.split                           Split Pane                       direction
pane.split.left                      Split Pane Left
pane.split.right                     Split Pane Right
pane.split.up                        Split Pane Up
pane.split.down                      Split Pane Down
pane.split.auto                      Split Pane Best Fit
pane.focus                           Focus Pane                       direction, wrap?
pane.focus.left                      Focus Pane Left
pane.focus.right                     Focus Pane Right
pane.focus.up                        Focus Pane Up
pane.focus.down                      Focus Pane Down
pane.focus_next                      Focus Next Pane
pane.focus_previous                  Focus Previous Pane
pane.move                            Move Pane                        direction
pane.move.left                       Move Pane Left
pane.move.right                      Move Pane Right
pane.move.up                         Move Pane Up
pane.move.down                       Move Pane Down
pane.float                           Float Pane
pane.new_floating                    New Floating Pane
pane.minimize_floating               Minimize Floating Window
pane.minimize_all_floating           Minimize Floating Windows
pane.zoom                            Zoom Pane
pane.close                           Close Pane
pane.close_others                    Close Other Panes
pane.balance                         Balance Splits
pane.resize                          Resize Pane                      direction, amount?
pane.move_to_new_tab                 Move Pane to New Tab
pane.move_to_tab                     Move Pane to Tab…
pane.go_to_directory                 Go to Directory…
pane.go_to                           Go to Anything…
pane.view_activity                   View Activity…
pane.insert_path                     Insert Path…
pane.copy_id                         Copy Pane ID
pane.rename                          Rename Pane
pane.paste                           Paste into Pane
pane.copy                            Copy from Pane
pane.select_all                      Select All in Pane
pane.send_key                        Send Key                         key
client.key.forward                   Send Key to Server
client.prompt.previous               Jump to Previous Prompt
client.prompt.next                   Jump to Next Prompt
client.scroll.page_up                Scroll Page Up
client.scroll.page_down              Scroll Page Down
client.quick_look                    Quick Look
client.mode.enter                    Enter Mode                       name, once?
client.mode.exit                     Exit Mode
client.mode.exit_all                 Exit All Modes
client.find.open                     Find…
client.find.next                     Find Next
client.find.previous                 Find Previous
client.font.increase                 Increase Font Size
client.font.decrease                 Decrease Font Size
client.font.reset                    Reset Font Size
client.sidebar.toggle                Toggle Sidebar
client.sidebar.activity.toggle       Toggle Activity
client.sidebar.activity.by_session   Show Activity by Session
client.sidebar.activity.by_priority  Show Activity by Priority
client.sidebar.filter.focus          Focus Tab Filter
client.tab_style.toggle              Toggle Toolbar Layout
client.toolbar.reveal                Reveal Toolbar
client.pane_header.reveal            Reveal Pane Header
client.theme.change                  Change Theme…                    name?
client.theme.import                  Import Theme File                path
client.appearance.switch_mode        Switch Appearance Mode           mode
client.config.copy_path              Copy Config File Path
client.config.reload                 Reload Config
]]
