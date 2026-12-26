--[[
================================================================================
  HYPRLAND CONFIG  (Lua)            ~/.config/hypr/hyprland.lua

  Almost everything you will want to change is in section 0 (SETTINGS).
  Sections 1-9 only read those settings, so you rarely need to scroll down.

    0. SETTINGS        programs, autostart, look, animation tuning, input
    1. MONITORS
    2. ENVIRONMENT
    3. AUTOSTART
    4. LOOK AND FEEL   general, decoration, blur, shadow, layouts, misc
    5. ANIMATIONS      curves + one line per animation (edit the table)
    6. INPUT
    7. RULES           window rules and layer rules (incl. the Quickshell windows)
    8. KEYBINDINGS     apps, windows, focus, workspaces, mouse, media keys
================================================================================
]]

--------------------------------------------------------------------------------
-- 0. SETTINGS  (edit here)
--------------------------------------------------------------------------------

local S = {}

-- Programs used by the keybindings in section 8
S.programs = {
  terminal = "kitty",
  file_manager = "luciole",
  browser = "zen-browser",
  editor = "vscodium",
  launcher = "qs ipc call launcher toggle", -- Quickshell app launcher
  lock = "qs ipc call lock lock",           -- Quickshell lock screen
  power_menu = "qs ipc call power toggle",  -- Quickshell power menu
}

-- Started once when Hyprland starts (order matters: wallpaper daemon first)
S.autostart = {
  "awww-daemon",
  "quickshell -p ~/.config/quickshell/shell.qml",
}

S.cursor = { theme = "Bibata-Modern-Ice", size = 24 }

-- Windows
S.look = {
  gaps_in = 7,
  gaps_out = 14,
  border_size = 1,
  border_active = "#ffffff",
  border_inactive = "#5c5c5c",
  rounding = 14,
  active_opacity = 0.95,
  inactive_opacity = 0.90,
  layout = "dwindle", -- dwindle | master | scrolling
}

-- Blur is the most expensive effect: if animations stutter, lower `passes` first
S.blur = { enabled = true, size = 5, passes = 3, vibrancy = 0.1696 }
S.shadow = { enabled = true, range = 4, render_power = 3, color = 0xee1a1a1a }

-- Animation tuning
S.anim = {
  enabled = true,
  speed_scale = 1.0, -- affects fades and exits, not springs
  workspace_style = "slidefade 20%",
  window_open_style = "popin 80%",
  window_close_style = "popin 85%",
}

S.input = {
  layout = "us",
  follow_mouse = 1,
  sensitivity = 0,       -- -1.0 .. 1.0, 0 = no change
  natural_scroll = true, -- touchpad
  swipe_fingers = 3,     -- workspace swipe (horizontal)
}

S.mod = "SUPER" -- main modifier ("SUPER" = Windows key)

--------------------------------------------------------------------------------
-- 1. MONITORS
--------------------------------------------------------------------------------

hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "1",
})

--------------------------------------------------------------------------------
-- 2. ENVIRONMENT
--------------------------------------------------------------------------------

hl.env("XCURSOR_THEME", S.cursor.theme)
hl.env("HYPRCURSOR_THEME", S.cursor.theme)
hl.env("XCURSOR_SIZE", tostring(S.cursor.size))
hl.env("HYPRCURSOR_SIZE", tostring(S.cursor.size))

--------------------------------------------------------------------------------
-- 3. AUTOSTART
--------------------------------------------------------------------------------

hl.on("hyprland.start", function()
  for _, cmd in ipairs(S.autostart) do
    hl.exec_cmd(cmd)
  end
  hl.exec_cmd("hypridle")
end)

--------------------------------------------------------------------------------
-- 4. LOOK AND FEEL
--------------------------------------------------------------------------------

hl.config({
  general = {
    gaps_in = S.look.gaps_in,
    gaps_out = S.look.gaps_out,
    border_size = S.look.border_size,
    col = {
      active_border = S.look.border_active,
      inactive_border = S.look.border_inactive,
    },
    resize_on_border = false,
    allow_tearing = false,
    layout = S.look.layout,
  },

  decoration = {
    rounding = S.look.rounding,
    rounding_power = 2,
    active_opacity = S.look.active_opacity,
    inactive_opacity = S.look.inactive_opacity,

    shadow = {
      enabled = S.shadow.enabled,
      range = S.shadow.range,
      render_power = S.shadow.render_power,
      color = S.shadow.color,
    },

    blur = {
      enabled = S.blur.enabled,
      size = S.blur.size,
      passes = S.blur.passes,
      vibrancy = S.blur.vibrancy,
    },
  },

  dwindle = { preserve_split = true },
  master = { new_status = "master" },
  scrolling = { fullscreen_on_one_column = true },

  layers = {
    -- false = newly mapped top layers render below an existing fullscreen window
    allow_new_top_layers_over_existing_fullscreen = true,
  },

  misc = {
    -- awww draws the wallpaper, so the built-in mascot / logo are not needed
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
    -- smoother resizing and dragging
    animate_manual_resizes = true,
    animate_mouse_windowdragging = true,
  },
})

-- "Smart gaps" (no gaps / border when a workspace has a single window): uncomment all four.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({ name = "no-gaps-wtv1", match = { float = false, workspace = "w[tv1]" }, border_size = 0, rounding = 0 })
-- hl.window_rule({ name = "no-gaps-f1",   match = { float = false, workspace = "f[1]" },   border_size = 0, rounding = 0 })

--------------------------------------------------------------------------------
-- 5. ANIMATIONS
--   5a. curves   : the building blocks
--   5b. the list : one line per animation, edit freely
--
--   Springs are tuned "critically damped" (damping = 2 * sqrt(stiffness)), so they
--   glide to a stop without wobbling. Lower the damping for a bouncier feel.
--------------------------------------------------------------------------------

-- 5a. Curves ------------------------------------------------------------------

local bezier = {
  easeOutQuint = { { 0.22, 1 }, { 0.36, 1 } },
  decel = { { 0.05, 0.7 }, { 0.1, 1 } }, -- fast start, long soft landing
  accel = { { 0.3, 0 }, { 0.8, 0.15 } }, -- for things leaving
}

local springs = {
  open = { mass = 1, stiffness = 260, damping = 25 },  -- small overshoot
  move = { mass = 1, stiffness = 240, damping = 28 },  -- barely any
  slide = { mass = 1, stiffness = 200, damping = 27 }, -- workspaces
}

for name, points in pairs(bezier) do
  hl.curve(name, { type = "bezier", points = points })
end

for name, s in pairs(springs) do
  hl.curve(name, { type = "spring", mass = s.mass, stiffness = s.stiffness, damping = s.damping })
end

-- 5b. Animation list ----------------------------------------------------------

hl.config({ animations = { enabled = S.anim.enabled } })

-- anim(leaf, speed, curve [, style])   `curve` is any name from 5a (spring or bezier)
local function anim(leaf, speed, curve, style)
  local a = { leaf = leaf, enabled = true, speed = speed * S.anim.speed_scale, style = style }
  if springs[curve] then
    a.spring = curve
  else
    a.bezier = curve
  end
  hl.animation(a)
end

anim("global", 8, "default")

-- Windows
anim("windows", 4, "move")
anim("windowsIn", 4, "open", S.anim.window_open_style)
anim("windowsOut", 2, "accel", S.anim.window_close_style)
anim("windowsMove", 4, "move")

-- Borders
anim("border", 5, "decel")

-- Fading
anim("fade", 3, "decel")
anim("fadeIn", 2.5, "decel")
anim("fadeOut", 2, "accel")
anim("fadeSwitch", 3, "decel")
anim("fadeShadow", 3, "decel")
anim("fadeDim", 4, "decel")
anim("fadePopups", 2, "decel")

-- Layer surfaces
anim("layers", 3, "decel")
anim("layersIn", 3, "decel", "popin 90%")
anim("layersOut", 2, "accel", "fade")
anim("fadeLayersIn", 2, "decel")
anim("fadeLayersOut", 2, "accel")

-- Workspaces
anim("workspaces", 4, "slide", S.anim.workspace_style)
anim("workspacesIn", 4, "slide", S.anim.workspace_style)
anim("workspacesOut", 4, "slide", S.anim.workspace_style)
anim("specialWorkspace", 4, "open", "slidefadevert 25%")

-- Zoom
anim("zoomFactor", 5, "easeOutQuint")

--------------------------------------------------------------------------------
-- 6. INPUT
--------------------------------------------------------------------------------

hl.config({
  input = {
    kb_layout = S.input.layout,
    kb_variant = "",
    kb_model = "",
    kb_options = "",
    kb_rules = "",

    follow_mouse = S.input.follow_mouse,
    sensitivity = S.input.sensitivity,

    touchpad = { natural_scroll = S.input.natural_scroll },
  },
})

hl.gesture({
  fingers = S.input.swipe_fingers,
  direction = "horizontal",
  action = "workspace",
})

-- Per-device example (see https://wiki.hypr.land/configuring/core/devices/)
-- hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

--------------------------------------------------------------------------------
-- 7. RULES
--------------------------------------------------------------------------------

-- 7a. Wind/w rules ------------------------------------------------------------

-- Ignore maximize requests from all apps
hl.window_rule({
  name = "suppress-maximize-events",
  match = { class = ".*" },
  suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
  name = "fix-xwayland-drags",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = true,
})

hl.window_rule({
  name = "move-hyprland-run",
  match = { class = "hyprland-run" },
  move = "20 monitor_h-120",
  float = true,
})

-- 7b. Layer rules (Quickshell) ------------------------------------------------
-- The shell animates its own bar, launcher and OSD. Turning Hyprland's layer
-- animation off for them avoids two animations fighting each other.

for _, ns in ipairs({ "clock-action-pill", "app-launcher", "osd", "power-menu", "toasts", "overview", "wallpaper-carousel", "cheatsheet", "alttab" }) do
  hl.layer_rule({
    name = "quickshell-no-anim-" .. ns,
    match = { namespace = "^" .. ns .. "$" },
    no_anim = true,
  })
end

-- Blur behind the volume / brightness OSD
hl.layer_rule({
  match = { namespace = "^(clock-action-pill|app-launcher|osd)$" },
  blur = true,
  ignore_alpha = 0.6,
})

-- 7c. Permissions (off by default) --------------------------------------------
-- hl.config({ ecosystem = { enforce_permissions = true } })
-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

--------------------------------------------------------------------------------
-- 8. KEYBINDINGS
--------------------------------------------------------------------------------

local M = S.mod
local P = S.programs

hl.bind(M .. " + Alt + X", hl.dsp.exec_cmd("flameshot full"))

-- 8a. Apps --------------------------------------------------------------------
hl.bind(M .. " + T", hl.dsp.exec_cmd(P.terminal))
hl.bind(M .. " + E", hl.dsp.exec_cmd(P.file_manager))
hl.bind(M .. " + W", hl.dsp.exec_cmd(P.browser))
hl.bind(M .. " + C", hl.dsp.exec_cmd(P.editor))
hl.bind(M .. " + Space", hl.dsp.exec_cmd(P.launcher))
hl.bind(M .. " + L", hl.dsp.exec_cmd(P.lock))
if P.power_menu ~= "" then
  hl.bind(M .. " + X", hl.dsp.exec_cmd(P.power_menu))
end
hl.bind(M .. " + period", hl.dsp.exec_cmd("qs ipc call launcher emoji"))
hl.bind(M .. " + V", hl.dsp.exec_cmd("qs ipc call launcher clipboard"))
hl.bind(M .. " + A", hl.dsp.exec_cmd("qs ipc call launcher windows"))
hl.bind(M .. " + B", hl.dsp.exec_cmd("qs ipc call wallpaper toggle"))
hl.bind(M .. " + slash", hl.dsp.exec_cmd("qs ipc call keys toggle"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd("qs ipc call alttab next"), { repeating = true })
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("qs ipc call alttab prev"), { repeating = true })
hl.bind("ALT + ALT_L", hl.dsp.exec_cmd("qs ipc call alttab select"), { release = true, transparent = true })

-- 8b. Session -----------------------------------------------------------------
hl.bind(
  M .. " + M",
  hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)

-- 8c. Windows -----------------------------------------------------------------
hl.bind(M .. " + Q", hl.dsp.window.close())
hl.bind(M .. " + Alt + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(M .. " + Alt + C", hl.dsp.window.center())
hl.bind(M .. " + U", hl.dsp.window.pseudo())
hl.bind(M .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
hl.bind("CTRL + SHIFT + S", hl.dsp.exec_cmd("sh ~/.config/quickshell/scripts/screenshot.sh region --copy --save"))
hl.bind(M .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(M .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

-- 8d. Focus -------------------------------------------------------------------
for _, dir in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(M .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

-- 8e. Workspaces --------------------------------------------------------------
-- SUPER + [1-9,0]          go to workspace 1-10
-- SUPER + SHIFT + [1-9,0]  move the focused window there
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind(M .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(M .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(M .. " + Tab", hl.dsp.exec_cmd("qs ipc call overview toggle"))

-- Scratchpad
hl.bind(M .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(M .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces
hl.bind(M .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(M .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- 8f. Mouse -------------------------------------------------------------------
hl.bind(M .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- 8g. Media keys --------------------------------------------------------------
-- Volume and brightness changes pop up the Quickshell OSD by themselves.
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
  { locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Needs the `playerctl` package
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
