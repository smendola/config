local wezterm = require 'wezterm'

local config = wezterm.config_builder()

config.dim_tint_factor = 0.33

-- config.dpi = 96

------------------------------------------------------------------------
-- Appearance
------------------------------------------------------------------------
config.window_frame = {
  -- The font used in the tab bar.
  -- Roboto Bold is the default; this font is bundled
  -- with wezterm.
  -- Whatever font is selected here, it will have the
  -- main font setting appended to it to pick up any
  -- fallback fonts you may have used there.
  font = wezterm.font { family = 'Roboto', weight = 'Medium' },

  -- The size of the font in the tab bar.
  -- Default to 10.0 on Windows but 12.0 on other systems
  font_size = 11,

  -- The overall background color of the tab bar when
  -- the window is focused
  active_titlebar_bg = '#333333',

  -- The overall background color of the tab bar when
  -- the window is not focused
  inactive_titlebar_bg = '#333333',
}

config.colors = {
  tab_bar = {
    active_tab = {
      fg_color = '#c0c0c0',
      bg_color = '#1a1b26' -- bg of Tokyo Night
    },
    -- The color of the inactive tab bar edge/divider
    inactive_tab_edge = '#575757',
  },
}

config.color_scheme = "Tokyo Night"
-- config.colors = {
--   foreground = "#ffffff",
--   background = "#000000",
-- }

config.font = wezterm.font_with_fallback {
  { family = 'JetBrains Mono', weight = 'Light' },
  'Noto Color Emoji',
}
config.char_select_font_size = 13.0
config.char_select_font = wezterm.font('JetBrains Mono')


-- Disable contextual ligatures: prevents != from rendering as ≠,
-- -> as →, etc. Keeps source characters visually distinct from math symbols.
config.harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' }

config.font_size = 10.5
config.line_height = 1.0
config.cell_width = 1.0

config.bold_brightens_ansi_colors = 'BrightOnly'

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------

config.initial_cols = 120
config.initial_rows = 35

-- config.window_decorations = "RESIZE"
config.window_close_confirmation = "NeverPrompt"

config.window_background_opacity = 1.0
config.text_background_opacity = 1.0

-- config.macos_window_background_blur = 20

config.enable_scroll_bar = true
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = false

------------------------------------------------------------------------
-- Cursor
------------------------------------------------------------------------

config.default_cursor_style = "SteadyBlock"
config.cursor_blink_rate = 800

------------------------------------------------------------------------
-- Scrolling
------------------------------------------------------------------------

config.scrollback_lines = 90000
config.enable_scroll_bar = true

------------------------------------------------------------------------
-- Performance
------------------------------------------------------------------------

config.front_end = "WebGpu"
config.max_fps = 120
config.animation_fps = 60

------------------------------------------------------------------------
-- Clipboard
------------------------------------------------------------------------

config.selection_word_boundary = " \t\n{}[]()\"'`,;:"

------------------------------------------------------------------------
-- Shell
------------------------------------------------------------------------

-- Linux example:
-- config.default_prog = { "/bin/bash", "-l" }

-- Windows example:
-- config.default_prog = { "pwsh.exe", "-NoLogo" }

------------------------------------------------------------------------
-- Key bindings
------------------------------------------------------------------------
local act = wezterm.action

-- Split H or V based on pane aspect ratio (wider → side by side, taller → top/bottom)
local function smart_split(window, pane)
  local dim = pane:get_dimensions()
  if dim.pixel_width > dim.pixel_height then
    window:perform_action(act.SplitHorizontal { domain = 'CurrentPaneDomain' }, pane)
  else
    window:perform_action(act.SplitVertical { domain = 'CurrentPaneDomain' }, pane)
  end
end

config.disable_default_key_bindings = false

config.leader = {
  key = "\\",
  mods = "CTRL",
  timeout_milliseconds = 1000,
}

config.keys = {
  -- Alternate Herdr prefix: Ctrl+Shift+A sends F12.
  {
    key = "A",
    mods = "CTRL|SHIFT",
    action = act.SendKey { key = "F12" },
  },
  {
    key = "p",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ActivateCommandPalette
  },

  -- Smart split: H or V based on pane aspect ratio
  {
    key = "=",
    mods = "ALT",
    action = wezterm.action_callback(smart_split),
  },

  -- Maximize current pane (zoom), hiding others; press again to restore
  {
    key = "Enter",
    mods = "CTRL|SHIFT",
    action = act.TogglePaneZoomState,
  },
  -- Split horizontally (left/right panes)
  {
    key = "\\",
    mods = "LEADER",
    action = act.SplitHorizontal { domain = "CurrentPaneDomain" },
  },

  -- Split vertically (top/bottom panes)
  {
    key = "-",
    mods = "LEADER",
    action = act.SplitVertical { domain = "CurrentPaneDomain" },
  },

  {
    key = "t",
    mods = "CTRL|SHIFT",
    action = wezterm.action.SpawnTab "CurrentPaneDomain",
  },

  {
    key = "w",
    mods = "CTRL|SHIFT",
    action = wezterm.action_callback(function(window, pane)
      local tabs = window:mux_window():tabs()
      window:perform_action(act.CloseCurrentTab { confirm = #tabs > 1 }, pane)
    end),
  },

  {
    key = "Enter",
    mods = "ALT",
    action = wezterm.action.ToggleFullScreen,
  },

  {
    key = "c",
    mods = "CTRL|SHIFT",
    action = wezterm.action.CopyTo "Clipboard",
  },

  {
    key = "v",
    mods = "CTRL|SHIFT",
    action = wezterm.action.PasteFrom "Clipboard",
  },

  {
    key = "l",
    mods = "CTRL|SHIFT",
    action = act.Multiple {
      act.ClearScrollback "ScrollbackAndViewport",
      act.SendKey { key = "l", mods = "CTRL" },
    },
  },

  {
    key = "Delete",
    mods = "CTRL|SHIFT",
    action = act.CloseCurrentPane { confirm = false },
  },

  -- Font size: increase/decrease by 1
  {
    key = "=",
    mods = "CTRL",
    action = wezterm.action_callback(function(window, _)
      local cfg = window:get_config_overrides() or {}
      local size = cfg.font_size or config.font_size
      cfg.font_size = size + 1
      window:set_config_overrides(cfg)
    end),
  },
  {
    key = "-",
    mods = "CTRL",
    action = wezterm.action_callback(function(window, _)
      local cfg = window:get_config_overrides() or {}
      local size = cfg.font_size or config.font_size
      cfg.font_size = math.max(1, size - 1)
      window:set_config_overrides(cfg)
    end),
  },

  -- Font size: reset to config default
  {
    key = "0",
    mods = "CTRL",
    action = wezterm.action_callback(function(window, _)
      local cfg = window:get_config_overrides() or {}
      cfg.font_size = config.font_size
      window:set_config_overrides(cfg)
    end),
  },
}

------------------------------------------------------------------------
-- Mouse
------------------------------------------------------------------------

config.mouse_bindings = {
  -- Plain click: complete selection only (do not open links)
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "NONE",
    action = act.CompleteSelection "ClipboardAndPrimarySelection",
  },

  -- Ctrl+Click: open link
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "CTRL",
    action = act.OpenLinkAtMouseCursor,
  },

  -- Middle click: paste from clipboard
  {
    event = { Down = { streak = 1, button = "Middle" } },
    mods = "NONE",
    action = act.PasteFrom "Clipboard",
  },

  -- Font size: Ctrl+scroll wheel
  {
    event = { Down = { streak = 1, button = { WheelUp = 1 } } },
    mods = "CTRL",
    action = wezterm.action_callback(function(window, _)
      local cfg = window:get_config_overrides() or {}
      local size = cfg.font_size or config.font_size
      cfg.font_size = size + 1
      window:set_config_overrides(cfg)
    end),
  },
  {
    event = { Down = { streak = 1, button = { WheelDown = 1 } } },
    mods = "CTRL",
    action = wezterm.action_callback(function(window, _)
      local cfg = window:get_config_overrides() or {}
      local size = cfg.font_size or config.font_size
      cfg.font_size = math.max(1, size - 1)
      window:set_config_overrides(cfg)
    end),
  },
}

------------------------------------------------------------------------
-- Hyperlinks
------------------------------------------------------------------------

config.hyperlink_rules = wezterm.default_hyperlink_rules()

------------------------------------------------------------------------
-- Launch Menu
------------------------------------------------------------------------

config.launch_menu = {
  -- {
  --   label = "Bash",
  --   args = { "/bin/bash", "-l" },
  -- },
}

------------------------------------------------------------------------
-- SSH Domains
------------------------------------------------------------------------

config.ssh_domains = {
  -- {
  --   name = "myserver",
  --   remote_address = "example.com",
  --   username = "me",
  -- },
}

------------------------------------------------------------------------
-- WSL Domains
------------------------------------------------------------------------

-- config.wsl_domains = {
--   {
--     name = "WSL:Ubuntu",
--     distribution = "Ubuntu",
--   },
-- }

------------------------------------------------------------------------
-- Multiplexer
------------------------------------------------------------------------

config.unix_domains = {
  {
    name = "mux",
  },
}

------------------------------------------------------------------------
-- Pane splitting
------------------------------------------------------------------------

config.default_workspace = "default"

------------------------------------------------------------------------
-- Window padding
------------------------------------------------------------------------

config.window_padding = {
  left = 4,
  right = 12,
  top = 2,
  bottom = 2,
}

------------------------------------------------------------------------
-- Bell
------------------------------------------------------------------------

config.audible_bell = "Disabled"
config.visual_bell = {
  fade_in_function = "EaseIn",
  fade_in_duration_ms = 100,
  fade_out_function = "EaseOut",
  fade_out_duration_ms = 100,
}

------------------------------------------------------------------------
-- Misc
------------------------------------------------------------------------

config.check_for_updates = true
config.automatically_reload_config = true
config.warn_about_missing_glyphs = false

-- Align emoji/Unicode width tables with modern Unicode so wide emojis
-- don't leave a stale character in the adjacent cell.
config.unicode_version = 15
config.allow_square_glyphs_to_overflow_width = "WhenFollowedBySpace"

------------------------------------------------------------------------
-- Events (examples)
------------------------------------------------------------------------

-- wezterm.on("gui-startup", function(cmd)
-- end)

-- wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
--   return tab.active_pane.title
-- end)

------------------------------------------------------------------------

return config
