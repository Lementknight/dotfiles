-- Hyprland config for Caelestia shell (Lua, Hyprland 0.56+)
-- Migrated from hyprland.conf on 2026-11-17. The old file is kept as
-- hyprland.conf.pre-lua; Hyprland ignores any .conf while this file exists.
-- Option names: /usr/share/hypr/stubs/hl.meta.lua

local home = os.getenv("HOME")
local qt = "/opt/qt6/6.11.2/gcc_64"
local shots = home .. "/Pictures/Screenshots"
-- Let require() find files next to this one (e.g. perf.lua)
local dir = (debug.getinfo(1, "S").source:match("^@(.*/)")) or (home .. "/.config/hypr/")
package.path = package.path .. ";" .. dir .. "?.lua"

----------------------------------------------------------------
-- Environment (Qt 6.11 + Caelestia)
----------------------------------------------------------------
-- No global LD_LIBRARY_PATH on purpose: /usr/local/bin/qs has an RPATH to the
-- Qt toolchain, and a session-wide override leaks the wrong Qt into every app.
hl.env("QML_IMPORT_PATH", "/usr/local/lib/qt6/qml:/lib/qt6/qml:" .. qt .. "/qml")
hl.env("PATH", qt .. "/bin:" .. home .. "/.local/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland") -- portals: hyprland-portals.conf already falls back to gtk
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("GDK_BACKEND", "wayland")
hl.env("XCURSOR_SIZE", "24")
-- Japanese input (fcitx5 + Mozc). GTK/foot use Wayland text-input, so no GTK_IM_MODULE.
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("SDL_IM_MODULE", "fcitx")

----------------------------------------------------------------
-- Monitors
----------------------------------------------------------------
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

----------------------------------------------------------------
-- Startup
----------------------------------------------------------------
hl.on("hyprland.start", function()
	hl.exec_cmd("/usr/libexec/hyprpolkitagent")
	hl.exec_cmd("hypr-persist")
	hl.exec_cmd("/usr/bin/foot --server")
	-- Japanese input: 半角/全角 toggles, 変換 = Japanese, 無変換 = English
	hl.exec_cmd("command -v fcitx5 >/dev/null && fcitx5 -d --replace")
	-- Caelestia runs as a systemd user service (auto-restarts on crash). Import the
	-- session env first so the unit can find Wayland and the Hyprland socket.
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start caelestia-shell.service"
	)
	-- Clipboard history for SUPER+V (only once cliphist is installed)
	hl.exec_cmd("command -v cliphist >/dev/null && wl-paste --watch cliphist store")
	-- hyprpaper/hypridle not started: Caelestia draws the wallpaper and handles idle/lock.
end)

----------------------------------------------------------------
-- Look and feel (Japan Night borders)
----------------------------------------------------------------
hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",
		touchpad = { natural_scroll = true, tap_to_click = true },
		accel_profile = "custom 1 0 3.5", -- flat 3.5x speed; last number = multiplier (was "flat")
		sensitivity = 1.0, -- range -1..1; 0 = 1.0x
	},
	gestures = { workspace_swipe_invert = false },
	general = {
		border_size = 2,
		col = {
			active_border = { colors = { "rgba(8aa6c1ff)", "rgba(2b5e8fff)" }, angle = 45 },
			inactive_border = "rgba(11304eff)",
		},
	},
	decoration = {
		rounding = 10,
		active_opacity = 0.95,
		inactive_opacity = 0.90,
		blur = { enabled = true, size = 3, passes = 1, new_optimizations = true },
	},
	animations = { enabled = true },
	-- After suspend the sleep hook restarts the shell, killing its lock; this lets
	-- the new shell take the lock back instead of showing "lock screen died".
	misc = { allow_session_lock_restore = true },
	dwindle = { preserve_split = true },
	master = { new_status = "master" },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

----------------------------------------------------------------
-- Window rules
----------------------------------------------------------------
hl.window_rule({
	name = "bazaar-float", -- comfortable size on the 1366x768 panel
	match = { class = "^(io.github.kolunmi.Bazaar)$" },
	float = true,
	size = "850 600",
	center = true,
})

----------------------------------------------------------------
-- Keybinds (Caelestia default layout) — see keybinds.lua
----------------------------------------------------------------
require("keybinds")

----------------------------------------------------------------
-- Performance overrides for the Haswell iGPU — loaded last so they win
----------------------------------------------------------------
require("perf")
