local wezterm = require 'wezterm'
local config  = wezterm.config_builder()
local act     = wezterm.action

-- On Windows, launch straight into WSL.
if wezterm.target_triple:find('windows') then
  config.default_domain = 'WSL:Ubuntu'
end

-- ── Performance (GPU) ──────────────────────────────────────────────────────
config.front_end               = 'WebGpu'
config.webgpu_power_preference = 'HighPerformance'
config.max_fps                 = 144
config.animation_fps           = 1        -- no easing animations = lower GPU churn
config.cursor_blink_rate       = 0

-- ── Font ───────────────────────────────────────────────────────────────────
config.font = wezterm.font_with_fallback {
  { family = 'JetBrainsMono Nerd Font', weight = 'Medium' },
  'Symbols Nerd Font Mono',
}
config.font_size         = 16.0
config.line_height       = 1.05
config.harfbuzz_features = { 'calt=1', 'clig=1', 'liga=1' }

-- ── Colors ─────────────────────────────────────────────────────────────────
config.colors = {
  foreground    = "#CBE0F0",
  background    = "#011423",
  cursor_bg     = "#47FF9C",
  cursor_border = "#47FF9C",
  cursor_fg     = "#011423",
  selection_bg  = "#033259",
  selection_fg  = "#CBE0F0",
  ansi    = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#0FC5ED", "#a277ff", "#24EAF7", "#24EAF7" },
  brights = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#A277FF", "#a277ff", "#24EAF7", "#24EAF7" },
}
config.color_scheme = 'Catppuccin Mocha'

-- ── Appearance ───────────────────────────────────────────────────────────────
config.window_background_opacity   = 0.9
config.macos_window_background_blur = 20
config.window_decorations          = 'RESIZE'
config.window_padding              = { left = 8, right = 8, top = 4, bottom = 4 }

config.use_fancy_tab_bar          = false
config.tab_bar_at_bottom          = true
config.hide_tab_bar_if_only_one_tab = true
config.scrollback_lines           = 50000
config.enable_scroll_bar          = false

-- ── Background image ─────────────────────────────────────────────────────────
-- Asset lives next to the config: install.sh links wezterm/assets -> ~/.wezterm-assets.
-- On Windows, copy the PNG to %USERPROFILE%\.wezterm-assets\ (see docs/wezterm.md).
-- A dark overlay layer keeps log text legible over the image.
local bg_image = wezterm.config_dir .. '/.wezterm-assets/bg-blurred-darker.png'
local bg_solid = { { source = { Color = '#011423' }, width = '100%', height = '100%' } }
if #wezterm.glob(bg_image) > 0 then
  config.background = {
    { source = { File = bg_image }, hsb = { brightness = 0.15, saturation = 0.9, hue = 1.0 } },
    { source = { Color = '#011423' }, width = '100%', height = '100%', opacity = 0.86 },
  }
end

-- ── Multiplexer: leader = CTRL-a (mirrors the old tmux prefix) ───────────────
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

config.keys = {
  -- Clear scrollback
  { key = 'k',     mods = 'CTRL|SHIFT', action = act.ClearScrollback 'ScrollbackAndViewport' },
  { key = 'k',     mods = 'SUPER',      action = act.ClearScrollback 'ScrollbackAndViewport' },

  -- Toggle fullscreen
  { key = 'Enter', mods = 'ALT',        action = act.ToggleFullScreen },

  -- Font size — Ctrl (WSL/Linux) + Cmd (macOS) both work
  { key = '=',     mods = 'CTRL',  action = act.IncreaseFontSize },
  { key = '-',     mods = 'CTRL',  action = act.DecreaseFontSize },
  { key = '0',     mods = 'CTRL',  action = act.ResetFontSize },
  { key = '=',     mods = 'SUPER', action = act.IncreaseFontSize },
  { key = '-',     mods = 'SUPER', action = act.DecreaseFontSize },
  { key = '0',     mods = 'SUPER', action = act.ResetFontSize },

  -- Background / opacity toggles
  { key = 'B', mods = 'CTRL|SHIFT', action = wezterm.action_callback(function(window)
      local o = window:get_config_overrides() or {}
      o.background = (o.background == nil) and bg_solid or nil  -- image <-> solid
      window:set_config_overrides(o)
    end) },
  { key = 'O', mods = 'CTRL|SHIFT', action = wezterm.action_callback(function(window)
      local o = window:get_config_overrides() or {}
      local cur = o.window_background_opacity or config.window_background_opacity
      if     cur > 0.95 then o.window_background_opacity = 0.8   -- 1.0 -> 0.8
      elseif cur < 0.85 then o.window_background_opacity = 0.9   -- 0.8 -> 0.9
      else                   o.window_background_opacity = 1.0   -- 0.9 -> 1.0
      end
      window:set_config_overrides(o)
    end) },

  -- ── Panes (LEADER) ──
  { key = '|', mods = 'LEADER|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } }, -- side-by-side
  { key = '-', mods = 'LEADER',       action = act.SplitVertical   { domain = 'CurrentPaneDomain' } }, -- stacked
  { key = 'h', mods = 'LEADER', action = act.ActivatePaneDirection 'Left'  },
  { key = 'j', mods = 'LEADER', action = act.ActivatePaneDirection 'Down'  },
  { key = 'k', mods = 'LEADER', action = act.ActivatePaneDirection 'Up'    },
  { key = 'l', mods = 'LEADER', action = act.ActivatePaneDirection 'Right' },
  { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
  { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane { confirm = true } },
  { key = 'r', mods = 'LEADER', action = act.ActivateKeyTable { name = 'resize_pane', one_shot = false } },

  -- ── Tabs (LEADER) ──
  { key = 'c', mods = 'LEADER', action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'n', mods = 'LEADER', action = act.ActivateTabRelative(1)  },
  { key = 'p', mods = 'LEADER', action = act.ActivateTabRelative(-1) },

  -- ── Workspaces / copy / passthrough (LEADER) ──
  { key = 's', mods = 'LEADER', action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' } },
  { key = 'w', mods = 'LEADER', action = act.ShowLauncherArgs { flags = 'FUZZY|TABS|WORKSPACES' } },
  { key = '[', mods = 'LEADER', action = act.ActivateCopyMode },
  { key = ']', mods = 'LEADER', action = act.PasteFrom 'Clipboard' },
  { key = 'a', mods = 'LEADER', action = act.SendKey { key = 'a', mods = 'CTRL' } }, -- literal C-a
}

-- LEADER + 1..9 -> jump to tab N
for i = 1, 9 do
  table.insert(config.keys, { key = tostring(i), mods = 'LEADER', action = act.ActivateTab(i - 1) })
end

config.key_tables = {
  resize_pane = {
    { key = 'h', action = act.AdjustPaneSize { 'Left',  2 } },
    { key = 'j', action = act.AdjustPaneSize { 'Down',  2 } },
    { key = 'k', action = act.AdjustPaneSize { 'Up',    2 } },
    { key = 'l', action = act.AdjustPaneSize { 'Right', 2 } },
    { key = 'Escape', action = 'PopKeyTable' },
    { key = 'Enter',  action = 'PopKeyTable' },
  },
}

-- ── Session persistence (replaces tmux-resurrect/continuum) ──────────────────
-- Single external dependency, wrapped in pcall so a fetch/API failure can never
-- break the terminal. To remove: delete this block + the LEADER S/R binds below.
local ok_resurrect, resurrect = pcall(function()
  return wezterm.plugin.require 'https://github.com/MLFlexer/resurrect.wezterm'
end)
if ok_resurrect then
  if not wezterm.target_triple:find('windows') then
    resurrect.state_manager.periodic_save() -- workspace snapshot every 15 min
  end
  table.insert(config.keys, {
    key = 'S', mods = 'LEADER|SHIFT',
    action = wezterm.action_callback(function()
      resurrect.state_manager.save_state(resurrect.workspace_state.get_workspace_state())
    end),
  })
  table.insert(config.keys, {
    key = 'R', mods = 'LEADER|SHIFT',
    action = wezterm.action_callback(function(win, pane)
      resurrect.fuzzy_loader.fuzzy_load(win, pane, function(id)
        local kind = string.match(id, '^([^/]+)')
        id = string.match(id, '([^/]+)$')
        id = string.match(id, '(.+)%..+$')
        if kind == 'workspace' then
          local state = resurrect.state_manager.load_state(id, 'workspace')
          resurrect.workspace_state.restore_workspace(state, {
            relative = true,
            restore_text = true,
            on_pane_restore = resurrect.tab_state.default_on_pane_restore,
          })
        end
      end)
    end),
  })
end

return config
