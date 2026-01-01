local wezterm = require 'wezterm'
local mux = wezterm.mux
local act = wezterm.action
local config = wezterm.config_builder()

-- WSL Setup
config.default_domain = 'WSL:Ubuntu-24.04'

-- ============================================================================
-- PLUGINS
-- ============================================================================

-- Tabline plugin for better tab/status bar
local tabline = wezterm.plugin.require('https://github.com/michaelbrusegard/tabline.wez')

-- Resurrect plugin for session persistence
local resurrect = wezterm.plugin.require('https://github.com/MLFlexer/resurrect.wezterm')

-- Smart workspace switcher
local workspace_switcher = wezterm.plugin.require('https://github.com/MLFlexer/smart_workspace_switcher.wezterm')

-- ============================================================================
-- FONT (Nerd Font for icons)
-- ============================================================================
-- Install: Download from https://www.nerdfonts.com/font-downloads
-- Recommended: JetBrainsMono Nerd Font or MesloLGS NF
config.font = wezterm.font_with_fallback({
  { family = 'JetBrainsMono Nerd Font', weight = 'Medium' },
  { family = 'JetBrains Mono', weight = 'Medium' },
  'Consolas',
})
config.font_size = 11

-- ============================================================================
-- APPEARANCE
-- ============================================================================
config.color_scheme = 'Catppuccin Mocha'
config.window_padding = { left = 8, right = 8, top = 8, bottom = 8 }
config.window_decorations = 'RESIZE'
config.window_background_opacity = 0.95

-- ============================================================================
-- TABLINE SETUP (replaces manual tab/status bar)
-- ============================================================================
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_max_width = 32

-- Tab colors for your projects
local tab_colors = {
  ['Contractor'] = { bg = '#f38ba8', fg = '#1e1e2e' },
  ['Workshop'] = { bg = '#7aa2f7', fg = '#1a1b26' },
  ['Blog'] = { bg = '#bd93f9', fg = '#282a36' },
  ['Worklog'] = { bg = '#fabd2f', fg = '#282828' },
}

tabline.setup({
  options = {
    icons_enabled = true,
    theme = 'Catppuccin Mocha',
    section_separators = { left = '', right = '' },
    component_separators = { left = '', right = '' },
    tab_separators = { left = '', right = '' },
  },
  sections = {
    tabline_a = { 'mode' },
    tabline_b = { 'workspace' },
    tabline_c = { ' ' },
    tab_active = {
      'index',
      { 'tab', padding = { left = 0, right = 1 } },
    },
    tab_inactive = {
      'index',
      { 'tab', padding = { left = 0, right = 1 } },
    },
    tabline_x = { 'ram', 'cpu' },
    tabline_y = { 'datetime' },
    tabline_z = { 'hostname' },
  },
  extensions = {},
})

tabline.apply_to_config(config)

-- Custom tab title colors (override tabline for your named tabs)
wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
  local title = tab.tab_title
  if title == nil or #title == 0 then
    title = tab.active_pane.title
  end

  local is_active = tab.is_active
  local colors_active = tab_colors[title]

  if colors_active then
    local c = is_active and colors_active or {
      bg = wezterm.color.parse(colors_active.bg):darken(0.5):tostring(),
      fg = wezterm.color.parse(colors_active.fg):lighten(0.3):tostring(),
    }
    local indicator = is_active and ' ● ' or '   '
    return {
      { Background = { Color = c.bg } },
      { Foreground = { Color = c.fg } },
      { Text = indicator .. title .. ' ' },
    }
  end
  -- Let tabline handle non-custom tabs
  return nil
end)

-- ============================================================================
-- RESURRECT (Session Persistence)
-- ============================================================================
-- Set save directory for Windows
resurrect.state_manager.change_state_save_dir(wezterm.home_dir .. '/.local/share/wezterm/resurrect/')

-- Periodic auto-save every 5 minutes
resurrect.state_manager.periodic_save({
  interval_seconds = 300,
  save_workspaces = true,
  save_windows = true,
  save_tabs = true,
})

-- Restore on startup (optional - uncomment if you want auto-restore)
-- wezterm.on('gui-startup', resurrect.state_manager.resurrect_on_gui_startup)

-- ============================================================================
-- WORKSPACE SWITCHER
-- ============================================================================
workspace_switcher.apply_to_config(config)

-- ============================================================================
-- LEADER KEY (tmux-style prefix)
-- ============================================================================
-- Press Ctrl+Space, then another key
config.leader = { key = 'Space', mods = 'CTRL', timeout_milliseconds = 1500 }

-- ============================================================================
-- QUICK SELECT (URLs, paths, hashes)
-- ============================================================================
config.quick_select_patterns = {
  -- Git hashes
  '[0-9a-f]{7,40}',
  -- URLs
  'https?://[^\\s]+',
  -- File paths
  '[\\w\\-\\./]+\\.[a-zA-Z]{1,4}',
  -- IP addresses
  '\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}',
  -- UUIDs
  '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
}

-- ============================================================================
-- COPY MODE (vim-style)
-- ============================================================================
config.key_tables = {
  copy_mode = {
    { key = 'Escape', mods = 'NONE', action = act.CopyMode 'Close' },
    { key = 'q', mods = 'NONE', action = act.CopyMode 'Close' },
    -- Movement
    { key = 'h', mods = 'NONE', action = act.CopyMode 'MoveLeft' },
    { key = 'j', mods = 'NONE', action = act.CopyMode 'MoveDown' },
    { key = 'k', mods = 'NONE', action = act.CopyMode 'MoveUp' },
    { key = 'l', mods = 'NONE', action = act.CopyMode 'MoveRight' },
    -- Word movement
    { key = 'w', mods = 'NONE', action = act.CopyMode 'MoveForwardWord' },
    { key = 'b', mods = 'NONE', action = act.CopyMode 'MoveBackwardWord' },
    { key = 'e', mods = 'NONE', action = act.CopyMode 'MoveForwardWordEnd' },
    -- Line movement
    { key = '0', mods = 'NONE', action = act.CopyMode 'MoveToStartOfLine' },
    { key = '$', mods = 'NONE', action = act.CopyMode 'MoveToEndOfLineContent' },
    { key = '^', mods = 'NONE', action = act.CopyMode 'MoveToStartOfLineContent' },
    -- Page movement
    { key = 'g', mods = 'NONE', action = act.CopyMode 'MoveToScrollbackTop' },
    { key = 'G', mods = 'SHIFT', action = act.CopyMode 'MoveToScrollbackBottom' },
    { key = 'u', mods = 'CTRL', action = act.CopyMode 'PageUp' },
    { key = 'd', mods = 'CTRL', action = act.CopyMode 'PageDown' },
    -- Selection
    { key = 'v', mods = 'NONE', action = act.CopyMode { SetSelectionMode = 'Cell' } },
    { key = 'V', mods = 'SHIFT', action = act.CopyMode { SetSelectionMode = 'Line' } },
    { key = 'v', mods = 'CTRL', action = act.CopyMode { SetSelectionMode = 'Block' } },
    -- Copy
    { key = 'y', mods = 'NONE', action = act.Multiple {
      { CopyTo = 'ClipboardAndPrimarySelection' },
      { CopyMode = 'Close' },
    }},
    -- Search
    { key = '/', mods = 'NONE', action = act.CopyMode 'EditPattern' },
    { key = 'n', mods = 'NONE', action = act.CopyMode 'NextMatch' },
    { key = 'N', mods = 'SHIFT', action = act.CopyMode 'PriorMatch' },
  },
  search_mode = {
    { key = 'Escape', mods = 'NONE', action = act.CopyMode 'Close' },
    { key = 'Enter', mods = 'NONE', action = act.CopyMode 'AcceptPattern' },
    { key = 'n', mods = 'CTRL', action = act.CopyMode 'NextMatch' },
    { key = 'p', mods = 'CTRL', action = act.CopyMode 'PriorMatch' },
  },
}

-- ============================================================================
-- KEYBINDINGS
-- ============================================================================
config.keys = {
  -- === LEADER KEY COMMANDS (Ctrl+Space, then key) ===
  -- Session management
  { key = 's', mods = 'LEADER', action = wezterm.action_callback(function(win, pane)
    resurrect.state_manager.save_state(resurrect.workspace_state.get_workspace_state())
    win:toast_notification('WezTerm', 'Session saved!', nil, 2000)
  end)},
  { key = 'r', mods = 'LEADER', action = wezterm.action_callback(function(win, pane)
    resurrect.fuzzy_loader.fuzzy_load(win, pane, function(id, label)
      local type = string.match(id, "^([^/]+)")
      id = string.match(id, "([^/]+)$")
      id = string.match(id, "(.+)%..+$")
      local state = resurrect.state_manager.load_state(id, 'workspace')
      resurrect.workspace_state.restore_workspace(state, {
        window = win,
        relative = true,
        restore_text = true,
        on_pane_restore = resurrect.tab_state.default_on_pane_restore,
      })
    end)
  end)},
  -- Workspace switcher
  { key = 'w', mods = 'LEADER', action = workspace_switcher.switch_workspace() },
  { key = 'W', mods = 'LEADER|SHIFT', action = workspace_switcher.switch_to_prev_workspace() },
  -- Splits (leader style)
  { key = '|', mods = 'LEADER', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'LEADER', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  -- Pane zoom toggle
  { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
  -- Close pane
  { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane { confirm = true } },

  -- === COPY MODE & QUICK SELECT ===
  { key = '[', mods = 'LEADER', action = act.ActivateCopyMode },
  { key = 'f', mods = 'LEADER', action = act.QuickSelect },
  { key = 'Space', mods = 'LEADER|CTRL', action = act.QuickSelect },

  -- === TABS (direct shortcuts) ===
  { key = 'T', mods = 'CTRL|SHIFT', action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'W', mods = 'CTRL|SHIFT', action = act.CloseCurrentTab { confirm = true } },
  { key = 'Tab', mods = 'CTRL', action = act.ActivateTabRelative(1) },
  { key = 'Tab', mods = 'CTRL|SHIFT', action = act.ActivateTabRelative(-1) },
  { key = '1', mods = 'ALT', action = act.ActivateTab(0) },
  { key = '2', mods = 'ALT', action = act.ActivateTab(1) },
  { key = '3', mods = 'ALT', action = act.ActivateTab(2) },
  { key = '4', mods = 'ALT', action = act.ActivateTab(3) },
  { key = '5', mods = 'ALT', action = act.ActivateTab(4) },
  { key = '6', mods = 'ALT', action = act.ActivateTab(5) },
  { key = '7', mods = 'ALT', action = act.ActivateTab(6) },
  { key = '8', mods = 'ALT', action = act.ActivateTab(7) },
  { key = '9', mods = 'ALT', action = act.ActivateTab(-1) }, -- Last tab

  -- === PANES (direct shortcuts) ===
  { key = '|', mods = 'CTRL|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '_', mods = 'CTRL|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'X', mods = 'CTRL|SHIFT', action = act.CloseCurrentPane { confirm = true } },
  { key = 'LeftArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Left' },
  { key = 'RightArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Right' },
  { key = 'UpArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Up' },
  { key = 'DownArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Down' },
  { key = 'LeftArrow', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Left', 5 } },
  { key = 'RightArrow', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Right', 5 } },
  { key = 'UpArrow', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Up', 5 } },
  { key = 'DownArrow', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Down', 5 } },
  -- Vim-style pane navigation
  { key = 'h', mods = 'ALT', action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'ALT', action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'ALT', action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'ALT', action = act.ActivatePaneDirection 'Right' },

  -- === UTILITY ===
  { key = 'P', mods = 'CTRL|SHIFT', action = act.ActivateCommandPalette },
  { key = 'L', mods = 'CTRL|SHIFT', action = act.ShowDebugOverlay },
  { key = 'R', mods = 'CTRL|SHIFT', action = act.ReloadConfiguration },
}

-- ============================================================================
-- STARTUP LAYOUT (your 4 tabs)
-- ============================================================================
wezterm.on('gui-startup', function(cmd)
  -- Tab 1: Contractor Sandbox (2 panes)
  local tab1, pane1a, window = mux.spawn_window({
    workspace = 'default',
    domain = { DomainName = 'WSL:Ubuntu-24.04' },
    cwd = '/home/justin/code/contractor-sandbox',
  })
  tab1:set_title('Contractor')

  local pane1b = pane1a:split({
    direction = 'Right',
    size = 0.5,
    domain = { DomainName = 'WSL:Ubuntu-24.04' },
    cwd = '/home/justin/code/contractor-sandbox',
  })

  wezterm.sleep_ms(500)
  pane1a:send_text('opencode\n')
  pane1b:send_text('opencode\n')

  -- Tab 2: Workshop Routing
  local tab2, pane2 = window:spawn_tab({
    domain = { DomainName = 'WSL:Ubuntu-24.04' },
    cwd = '/home/justin/code/contractor-sandbox-workshop-routing/workshop-routing',
  })
  tab2:set_title('Workshop')
  wezterm.sleep_ms(200)
  pane2:send_text('opencode\n')

  -- Tab 3: Blog
  local tab3, pane3 = window:spawn_tab({
    domain = { DomainName = 'WSL:Ubuntu-24.04' },
    cwd = '/home/justin/code/blog',
  })
  tab3:set_title('Blog')

  -- Tab 4: Worklog
  local tab4, pane4 = window:spawn_tab({
    domain = { DomainName = 'WSL:Ubuntu-24.04' },
    cwd = '/home/justin/code/worklog',
  })
  tab4:set_title('Worklog')

  -- Activate first tab and maximize
  tab1:activate()
  pane1a:activate()
  window:gui_window():maximize()
end)

return config
