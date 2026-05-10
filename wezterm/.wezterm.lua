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

config.colors = {
	foreground = "#CBE0F0",
	background = "#011423",
	cursor_bg = "#47FF9C",
	cursor_border = "#47FF9C",
	cursor_fg = "#011423",
	selection_bg = "#033259",
	selection_fg = "#CBE0F0",
	ansi = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#0FC5ED", "#a277ff", "#24EAF7", "#24EAF7" },
	brights = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#A277FF", "#a277ff", "#24EAF7", "#24EAF7" },
}


config.color_scheme = 'Catppuccin Mocha'
config.window_background_opacity = 0.9
config.macos_window_background_blur = 20
config.window_decorations = 'RESIZE'
config.window_padding = { left = 8, right = 8, top = 4, bottom = 4 }

config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = true

-- Both CTRL (Linux/WSL) and SUPER (Cmd on macOS) bindings.
-- WezTerm has many defaults already; these supplement them.
config.keys = {
  -- Clear scrollback
  { key = 'k',     mods = 'CTRL|SHIFT', action = act.ClearScrollback 'ScrollbackAndViewport' },
  { key = 'k',     mods = 'SUPER',      action = act.ClearScrollback 'ScrollbackAndViewport' },

  -- Toggle fullscreen
  { key = 'Enter', mods = 'ALT',        action = act.ToggleFullScreen },

  -- Font size — Ctrl (WSL/Linux) + Cmd (Mac) both work
  { key = '=',     mods = 'CTRL',       action = act.IncreaseFontSize },
  { key = '-',     mods = 'CTRL',       action = act.DecreaseFontSize },
  { key = '0',     mods = 'CTRL',       action = act.ResetFontSize },
  { key = '=',     mods = 'SUPER',      action = act.IncreaseFontSize },
  { key = '-',     mods = 'SUPER',      action = act.DecreaseFontSize },
  { key = '0',     mods = 'SUPER',      action = act.ResetFontSize },
}

config.scrollback_lines = 50000
config.enable_scroll_bar = false

return config
