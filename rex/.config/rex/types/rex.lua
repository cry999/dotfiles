---@meta
-- Rex (0.1.0-preview.14 / api revision 12) の Lua API 型定義。
-- Rex 本体は型定義を同梱していないため、`rex do -e` で実行時の API を調べて手書きしたもの。
-- 実行時には読み込まれない (lua_ls 専用)。シグネチャが不明な箇所は緩い型にしてある。
-- ランタイムは GopherLua (Lua 5.1)。

---キー列。`+` で修飾キー、`>` でシーケンスを表す。例: `'ctrl+t>r'`, `'cmd+w'`
---モード内のキーは `モード名/キー` と書く。例: `'resize/left'`
---@alias rex.Keys string

---アクションが実行された場所。Rex が値を知らないフィールドは存在しない。
---@class rex.ActionContext
---@field session_id? string アクションの対象セッション
---@field block_id? string アクションの対象ブロック (通常はフォーカス中のもの)
---@field client_id? string アクションを要求したクライアント
---@field origin? 'key'|'palette'|'cli'|'api'|'script' 実行経路
---@field server? any

---キーに割り当てた関数へ渡されるイベント。
---@class rex.KeyEvent
---@field keybinding rex.Keys 押されたキー
---@field prefix? rex.Keys[] シーケンスの場合、それより前に押されたキー

---@class rex.ActionSpec
---@field name string `rex do NAME` で呼び出す名前 (小文字・数字・アンダースコア)
---@field title string コマンドパレットに表示される名前
---`args` は引数がなくても常にテーブル。戻り値がアクションの結果になる (nil / true は結果なし)。
---@field run fun(ctx: rex.ActionContext, args: table<string, any>): any
---@field description? string
---@field category? string 既定は `Actions`
---@field keywords? string[]
---引数の宣言。例: `{ file = 'string', ratio = 'number?' }`。`type` キーを持つテーブルは JSON Schema として扱われる。
---@field args? table<string, any>
---@field repeats? boolean
---@field [string] any

---@class rex.Layout

---@class rex.json
local json = {}

---@param value any
---@return string
function json.encode(value) end

---@param text string
---@return any
function json.decode(text) end

---@class rex.layout
local layout = {}

---@param spec table
---@return rex.Layout
function layout.block(spec) end

---@param size number
---@param ... any
---@return rex.Layout
function layout.horizontal(size, ...) end

---@param size number
---@param ... any
---@return rex.Layout
function layout.vertical(size, ...) end

---@class rex.block
local block = {}

---ブロックのアクション / メソッドを呼ぶ。例: `'com.superlogical.terminal.reset'`
---@param name string
---@param ... any
---@return any
function block.call(name, ...) end

---@class rex.client
local client = {}

---クライアントアクションをキューに積む。
---@param name rex.ActionName
---@param args? table<string, any>
function client.queue(name, args) end

---@class rex.exec
---@field [string] any
local exec = {}

---@param spec? table
---@return any
function exec.start(spec) end

---`rex.session.list` などサーバー API の `session.*` を動的に解決する。
---@class rex.session
---@field attach fun(...: any): any
---@field detach fun(...: any): any
---@field [string] fun(...: any): any

---`rex.server(LABEL)` が返す、別ホスト向けの API ヘルパー。
---@class rex.Api
---@field block rex.block
---@field client rex.client
---@field exec rex.exec
---@field session rex.session
local Api = {}

---サーバー API を呼ぶ。例: `rex.call('session.list')`
---@param method string
---@param params? table<string, any>
---@return any
function Api.call(method, params) end

---アクションを実行する。スクリプトが定義したものはその場で、それ以外はサーバーに依頼する。
---@param name rex.ActionName
---@param args? table<string, any>
---@return any
function Api.invoke(name, args) end

---@class rex : rex.Api
---`rex do` に渡された引数 (KEY=VALUE)。
---@field args table<string, any>
---@field json rex.json
---@field layout rex.layout
rex = {}

---キーにアクションを割り当てる。
---関数を渡した場合は `fn(ctx, ev)` で呼ばれ、`true` を返すと処理済みになる。
---`false` か何も返さなければ次に新しい関数バインドが試され、どれも処理しなければキーはターミナルに送られる。
---関数はモード内のキーには割り当てられない。
---@param keys rex.Keys
---@param action rex.ActionName|fun(ctx: rex.ActionContext, ev: rex.KeyEvent): boolean?
---@param args? table<string, any> アクションに渡す引数。関数を割り当てる場合は使わない
function rex.bind(keys, action, args) end

---キーの割り当てを取り除く。Rex 既定の割り当ても対象。
---@param keys rex.Keys
---@param action? rex.ActionName 指定するとそのアクションへの割り当てだけを取り除く
---@return integer removed 取り除いた数
function rex.unbind(keys, action) end

---init.lua が定義したバインドの一覧。
---@return table[]
function rex.bindings() end

---モードを定義する。`client.mode.enter` の `name` で入る。
---@param name string
---@param spec table
function rex.mode(name, spec) end

---定義済みモードの一覧。
---@return table[]
function rex.modes() end

---アクションを定義する。
---@param spec rex.ActionSpec
function rex.action(spec) end

---ホストを宣言する。
---@param spec table
function rex.host(spec) end

---`rex hosts` が列挙するホストのラベル。
---@return string[]
function rex.servers() end

---指定ホスト向けの API ヘルパーを返す。
---@param label string
---@return rex.Api
function rex.server(label) end

---イベントハンドラを登録する。
---@param event string
---@param handler fun(event: table): any
function rex.on(event, handler) end

---イベントを待つ。
---@param event string
---@param filter? table|fun(event: table): boolean
---@param timeout? number 秒
---@return table? event
function rex.wait(event, filter, timeout) end

---@param seconds number
---@param fn fun()
function rex.after(seconds, fn) end

---@param seconds number
---@param fn fun()
function rex.every(seconds, fn) end

---@param seconds number
function rex.sleep(seconds) end

---スクリプトを終了する (`rex do` の終了コード)。
---@param code? integer
function rex.stop(code) end

---ログを書き出す。スクリプトではターミナルに出力される。
---@param level 'debug'|'info'|'warn'|'error' 省略時は `info`
---@param message string
---@overload fun(message: string)
function rex.log(level, message) end
