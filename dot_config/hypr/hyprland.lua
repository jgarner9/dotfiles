-- #######################################################################################
-- HYPRLAND CONFIG (lua)
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/
-- #######################################################################################

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
local hyprDir = os.getenv("HOME") .. "/.config/hypr"
local activeLayout = hyprDir .. "/active-layout.lua"
local layoutFile = io.open(activeLayout, "r")
if layoutFile then
    layoutFile:close()
    dofile(activeLayout)
else
    dofile(hyprDir .. "/desk-layout.lua")
end
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal = "kitty"
local fileManager = "kitty --hold -T superfile spf"
local menu = "wofi --show drun"
local browser = "firefox"

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
hl.on("hyprland.start", function()
	-- hl.exec_cmd(terminal)
	-- hl.exec_cmd("nm-applet")
	hl.exec_cmd("waybar")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprpaper")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "21")
hl.env("HYPRCURSOR_SIZE", "21")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 20,

		border_size = 2,

		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},

		-- Set to true to enable resizing windows by clicking and dragging on borders and gaps
		resize_on_border = false,

		-- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
		allow_tearing = false,

		layout = "dwindle",
	},

	decoration = {
		rounding = 10,
		rounding_power = 2,

		-- Change transparency of focused and unfocused windows
		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},

		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
	dwindle = {
		preserve_split = true, -- You probably want this
	},
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
	master = {
		new_status = "master",
	},
})

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		mouse_move_enables_dpms = true,
		key_press_enables_dpms = false,
		force_default_wallpaper = 0, -- Set to 0 or 1 to disable the anime mascot wallpapers (hyprpaper handles wallpapers)
		disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
		disable_splash_rendering = true, -- no splash quote at the bottom of the background
	},
})

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = -0.6, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = false,
		},
	},
})

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- See https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd("~/.config/hypr/toggle-tv"), { description = "Toggle Hisense TV and desk monitors" })
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())

-- System TUIs: kitty --class tui.<name> opens floating and centred (rule at the bottom).
-- Waybar's module clicks launch the same classes.
local function tui(cmd) return hl.dsp.exec_cmd("kitty --class tui." .. cmd .. " " .. cmd) end
hl.bind(mainMod .. " + CTRL + M", tui("btop"), { description = "System monitor (btop)" })
hl.bind(mainMod .. " + CTRL + N", tui("nmtui"), { description = "Network (nmtui)" })
hl.bind(mainMod .. " + CTRL + B", tui("bluetui"), { description = "Bluetooth (bluetui)" })
hl.bind(mainMod .. " + CTRL + A", tui("wiremix"), { description = "Audio mixer (wiremix)" })

-- Notifications (swaync) and session
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Notification panel" })
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -d -sw"), { description = "Toggle do-not-disturb" })
hl.bind(mainMod .. " + escape", hl.dsp.exec_cmd("loginctl lock-session"), { description = "Lock" })
hl.bind(mainMod .. " + SHIFT + escape", hl.dsp.exec_cmd("systemctl suspend"), { description = "Suspend" })

-- Cursor mode: drive the pointer from the keyboard. SUPER+G enters; Escape leaves.
-- Waybar's hyprland/submap module shows when it's on. Unbound keys still reach the app.
--
-- Why it's built this way (Hyprland 0.57, keybinds/Manager.cpp): key repeat is
-- cancelled whenever an input device is removed or a scroll event arrives. Every
-- wlrctl call creates and destroys a virtual pointer, so wlrctl-driven binds fire once.
--   * Movement uses Hyprland's own cursor warp (no device), so normal repeat works.
--   * Scrolling uses wlrctl, repeated by a Lua timer while hl.is_key_down() holds.
--   * Clicks use wlrctl (needs wlrctl from the AUR); they don't need repeat.
local function ptr(args) return hl.dsp.exec_cmd("wlrctl pointer " .. args) end

local function nudge(dx, dy)
	return function()
		local p = hl.get_cursor_pos()
		if p then hl.dispatch(hl.dsp.cursor.move({ x = p.x + dx, y = p.y + dy })) end
	end
end

local SCROLL_DELAY_MS, SCROLL_EVERY_MS = 250, 40
local scroll = { key = nil, args = nil }
local scrollTimer = hl.timer(function()
	if scroll.key and hl.is_key_down(scroll.key) and hl.get_current_submap() == "cursor" then
		hl.dispatch(ptr("scroll " .. scroll.args))
	else
		scroll.key = nil
		scrollTimer:set_enabled(false)
	end
end, { timeout = SCROLL_EVERY_MS, type = "repeat" })
scrollTimer:set_enabled(false)

local function scroller(key, args)
	return function()
		scroll.key, scroll.args = key, args
		hl.dispatch(ptr("scroll " .. args))
		scrollTimer:set_timeout(SCROLL_DELAY_MS) -- first repeat after the delay, then every SCROLL_EVERY_MS
	end
end

hl.bind(mainMod .. " + G", hl.dsp.submap("cursor"), { description = "Cursor mode" })

-- Hint clicking (wl-kbptr, OpenCV build; theme in ~/.config/wl-kbptr/config).
-- Type the label shown on a target; Backspace steps back, Escape cancels.
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd("wl-kbptr -o modes=floating,click -o mode_floating.source=detect"),
	{ description = "Hint click (detected elements)" })
hl.bind(mainMod .. " + CTRL + G", hl.dsp.exec_cmd("wl-kbptr -o modes=tile,bisect"),
	{ description = "Hint grid (tile, then bisect; g/h/b click)" })
hl.define_submap("cursor", function()
	local step, big = 20, 120
	for key, d in pairs({ h = { -1, 0 }, j = { 0, 1 }, k = { 0, -1 }, l = { 1, 0 } }) do
		hl.bind(key, nudge(d[1] * step, d[2] * step), { repeating = true })
		hl.bind("SHIFT + " .. key, nudge(d[1] * big, d[2] * big), { repeating = true })
	end
	hl.bind("s", ptr("click left"))
	hl.bind("return", ptr("click left"))
	hl.bind("d", ptr("click middle"))
	hl.bind("f", ptr("click right"))
	-- wlrctl pointer scroll <vertical> <horizontal>; positive is down / right
	hl.bind("e", scroller("e", "10 0"))
	hl.bind("r", scroller("r", "-10 0"))
	hl.bind("t", scroller("t", "0 -10"))
	hl.bind("g", scroller("g", "0 10"))
	-- a: jump with hints (no click), then come back to cursor mode to fine-tune.
	-- Leave the submap first, or these binds would eat the letters typed into wl-kbptr.
	hl.bind("a", function()
		hl.dispatch(hl.dsp.submap("reset"))
		hl.dispatch(hl.dsp.exec_cmd([[wl-kbptr -o modes=floating -o mode_floating.source=detect; hyprctl dispatch 'hl.dsp.submap("cursor")']]))
	end)
	hl.bind("escape", hl.dsp.submap("reset"))
end)

-- Move focus with mainMod + vim arrow keys
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Move the active window to the previous or next existing workspace and follow it.
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ workspace = "e-1", follow = true }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ workspace = "e+1", follow = true }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ workspace = "e-1", follow = true }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ workspace = "e+1", follow = true }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = true }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic", follow = true }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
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
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rule
-- hl.window_rule({
--     name  = "float-kitty",
--     match = { class = "^(kitty)$", title = "^(kitty)$" },
--     float = true,
-- })

-- System TUIs launched with kitty --class tui.<name> (keybinds + waybar clicks)
hl.window_rule({
    name   = "float-system-tuis",
    match  = { class = "^tui\\..*$" },
    float  = true,
    size   = "1200 750",
    center = true,
})
