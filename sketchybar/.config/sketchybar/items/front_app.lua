local sbar = require('sketchybar')

local settings = require('settings')
local colors = require('colors')
local theme = colors.palette[settings.theme]

local front_app = sbar.add('item', 'front_app', {
})
front_app:subscribe('front_app_switched', function(env)
  front_app:set {
    label = {
      string = env.INFO,
    },
  }
end)
front_app:subscribe('mouse.clicked', function(env)
end)
