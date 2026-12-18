local sbar = require('sketchybar')
local settings = require('settings')
local colors = require('colors')
local theme = colors.palette[settings.theme]
local space_icons = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }

for i, icon in ipairs(space_icons) do
  local space = sbar.add('item', {
    icon = {
      string = icon,
      padding_left = 10,
      padding_right = 15,
      highlight_color = theme.mauve,
    },
    label = {
      fond = 'sketchybar-app-font:Regular:16.0',
      padding_right = 20,
      drawing = false, -- フォーカスされている時だけ利用する

      background = {
        height = 26,
        drawing = true,
        color = theme.crust,
        corner_radius = 8,
      },
    },
    padding_left = 2,
    padding_right = 2,
  })

  space:subscribe('mouse.clicked', function(env)
    os.execute('aerospace workspace next')
  end)
  space:subscribe('*', function(env)
    if env.AEROSPACE_FOCUSED_WORKSPACE == i then
      space:set {
        icon = {
          highlight = true,
        },
      }
    end
  end)
end
