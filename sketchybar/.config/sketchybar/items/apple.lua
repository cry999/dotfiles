local sbar = require('sketchybar')
local icons = require('icons')
local settings = require('settings')
local colors = require('colors')
local theme = colors.palette[settings.theme]

sbar.add('item', { width = 5 })
local apple = sbar.add('item', {
  icon = {
    font = { size = 16.0 },
    string = icons.apple,
    padding_right = 8,
    padding_left = 8,
  },
  label = { drawing = false },
  background = {
    color = theme.crust,
    border_color = theme.surface1,
    border_width = 1,
  },
  padding_right = 1,
  padding_left = 1,
  -- TODO: click script
})
sbar.add('bracket', { apple.name }, {
  background = {
    color = '0x00000000',
    height = 30,
    border_color = theme.overlay0,
  }
})
sbar.add('item', { width = 7 })
