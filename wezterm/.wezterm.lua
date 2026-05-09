local wezterm = require 'wezterm'
local config  = wezterm.config_builder()
local act     = wezterm.action

if wezterm.target_triple:find('windows') then
  config.default_domain = 'WSL:Ubuntu'
end

config.front_end = 'WebGpu'
config.webgpu_power_preference = 'HighPerformance'
config.max_fps = 144
config.cursor_blink_rate = 0

config.font = wezterm.font_with_fallback {
  { family = 'JetBrainsMono Nerd Font', weight = 'Medium' },
  'Symbols Nerd Font Mono',
}
config.font_size = 13.0
config.line_height = 1.05
config.harfbuzz_features = { 'calt=1', 'clig=1', 'liga=1' }

config.color_scheme = 'Catppuccin Mocha'
config.window_background_opacity = 0.97
config.macos_window_background_blur = 20
config.window_decorations = 'RESIZE'
config.window_padding = { left = 8, right = 8, top = 4, bottom = 4 }

config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = true

config.keys = {
  { key = 'k',     mods = 'CTRL|SHIFT', action = act.ClearScrollback 'ScrollbackAndViewport' },
  { key = 'Enter', mods = 'ALT',        action = act.ToggleFullScreen },
  { key = '=',     mods = 'CTRL',       action = act.IncreaseFontSize },
  { key = '-',     mods = 'CTRL',       action = act.DecreaseFontSize },
  { key = '0',     mods = 'CTRL',       action = act.ResetFontSize },
}

config.scrollback_lines = 50000
config.enable_scroll_bar = false

return config
