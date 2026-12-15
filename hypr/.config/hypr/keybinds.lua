-- Keybinds: Caelestia's default layout, adapted to this machine.
-- Loaded from hyprland.lua. Upstream reference:
--   ~/.config/rice-reset-backup-20261117-170933/hypr/hyprland/keybinds.lua
-- Local changes from upstream are marked "local:".

local exec   = hl.dsp.exec_cmd
local global = function(name) return hl.dsp.global("caelestia:" .. name) end
local shots  = os.getenv("HOME") .. "/Pictures/Screenshots"

local locked           = { locked = true }
local repeating        = { repeating = true }
local locked_repeating = { locked = true, repeating = true }
local mouse            = { mouse = true }

-- Bind one action to one key or a list of keys
local function bind(keys, action, opts)
    if type(keys) == "string" then keys = { keys } end
    for _, k in ipairs(keys) do hl.bind(k, action, opts) end
end

-- Apps (local: Chrome, VS Code Insiders, Nautilus, footclient are what's installed)
local terminal      = "footclient"
local browser       = "flatpak run com.google.Chrome"
local editor        = "code-insiders"
local fileExplorer  = "nautilus"
local audioSettings = "gnome-control-center sound"

----------------------------------------------------------------
-- Shell
----------------------------------------------------------------
-- Tap Super = launcher (fires on release, same as upstream Caelestia's Lua config).
-- No interrupt binds: catchall only works inside submaps, and sharing the
-- mouse buttons with the drag binds below risks breaking SUPER+drag.
bind("SUPER + SUPER_L", global("launcher"), { release = true })
bind("SUPER + R",       global("launcher"))                        -- local: was the to-do workspace

bind("CTRL + ALT + Delete", global("session"))
bind("SUPER + N",           global("sidebar"))
bind("SUPER + K",           global("showall"))
bind("CTRL + ALT + C",      global("clearNotifs"), locked)
bind("SUPER + L",           global("lock"))
-- Lock screen died? Restart the shell and lock again
bind("SUPER + ALT + L", function()
    hl.exec_cmd("systemctl --user restart caelestia-shell.service")
    hl.dispatch(global("lock"))
end, locked)
-- local: the shell runs as a systemd service here, so use systemctl
bind("CTRL + SUPER + SHIFT + R", exec("systemctl --user stop caelestia-shell.service"),    { release = true })
bind("CTRL + SUPER + ALT + R",   exec("systemctl --user restart caelestia-shell.service"), { release = true })

----------------------------------------------------------------
-- Workspaces
----------------------------------------------------------------
-- Numbers act within the current group of 10 (CTRL picks the group)
local function wsaction(action, range, i)
    return function()
        local ws = hl.get_active_workspace()
        local id = (ws and type(ws.id) == "number" and ws.id >= 1) and ws.id or 1
        local slot = (id - 1) % 10 + 1
        local z = range == "group" and ((i - 1) * 10 + slot) or (math.floor((id - 1) / 10) * 10 + i)
        if action == "move" then
            hl.dispatch(hl.dsp.window.move({ workspace = z }))
        elseif action == "move_silent" then
            hl.dispatch(hl.dsp.window.move({ workspace = z, follow = false }))
        else
            hl.dispatch(hl.dsp.focus({ workspace = z }))
        end
    end
end

for i = 1, 10 do
    local k = tostring(i % 10)
    bind("SUPER + " .. k,              wsaction("focus", "", i))
    bind("SUPER + ALT + " .. k,        wsaction("move", "", i))
    bind("SUPER + SHIFT + " .. k,      wsaction("move_silent", "", i))
    bind("CTRL + SUPER + " .. k,       wsaction("focus", "group", i))
    bind("CTRL + SUPER + ALT + " .. k, wsaction("move", "group", i))
end

bind({ "SUPER + Page_Up",   "CTRL + SUPER + Left"  }, hl.dsp.focus({ workspace = "-1" }), repeating)
bind({ "SUPER + Page_Down", "CTRL + SUPER + Right" }, hl.dsp.focus({ workspace = "+1" }), repeating)
bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "-1" }))
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }))
bind("CTRL + SUPER + mouse_up",   hl.dsp.focus({ workspace = "-10" }))
bind("CTRL + SUPER + mouse_down", hl.dsp.focus({ workspace = "+10" }))

bind({ "SUPER + ALT + Page_Up",   "CTRL + SUPER + SHIFT + Left"  }, hl.dsp.window.move({ workspace = "-1" }), repeating)
bind({ "SUPER + ALT + Page_Down", "CTRL + SUPER + SHIFT + Right" }, hl.dsp.window.move({ workspace = "+1" }), repeating)
bind("SUPER + ALT + mouse_up",   hl.dsp.window.move({ workspace = "-1" }))
bind("SUPER + ALT + mouse_down", hl.dsp.window.move({ workspace = "+1" }))
bind({ "SUPER + ALT + S", "CTRL + SUPER + SHIFT + Up" }, hl.dsp.window.move({ workspace = "special:special" }))
bind("CTRL + SUPER + SHIFT + Down", hl.dsp.window.move({ workspace = "e+0" }))

-- Special (pop-up) workspaces. Opening one starts its app if it isn't running.
local special_apps = {
    music         = { class = "Spotify", cmd = "spotify" },
    communication = { class = "discord", cmd = "discord" },
    sysmon        = { class = "btop",    cmd = "foot -a btop -T btop btop" },
}
local function toggle_special(name)
    return function()
        local active = hl.get_active_special_workspace()
        if name == "special" then   -- SUPER+S closes whichever special workspace is open
            local target = active and active.name:gsub("^special:", "") or "special"
            return hl.dispatch(hl.dsp.workspace.toggle_special(target))
        end
        local app = special_apps[name]
        local on_it = active and active.name == "special:" .. name
        if not on_it and app then
            for _, w in ipairs(hl.get_windows() or {}) do
                if w.class == app.class then
                    hl.dispatch(hl.dsp.window.move({ window = w, workspace = "special:" .. name, follow = false }))
                    return hl.dispatch(hl.dsp.workspace.toggle_special(name))
                end
            end
            hl.dispatch(hl.dsp.exec_cmd(app.cmd, { workspace = "special:" .. name }))
        end
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
    end
end
bind("SUPER + S",              toggle_special("special"))
bind("SUPER + M",              toggle_special("music"))
bind("SUPER + D",              toggle_special("communication"))
bind("CTRL + SHIFT + Escape",  toggle_special("sysmon"))

----------------------------------------------------------------
-- Windows
----------------------------------------------------------------
bind("ALT + TAB",               hl.dsp.window.cycle_next(), repeating)
bind("SHIFT + ALT + TAB",       hl.dsp.window.cycle_next({ next = false }), repeating)
bind("CTRL + ALT + TAB",        hl.dsp.group.next(), repeating)
bind("CTRL + SHIFT + ALT + TAB", hl.dsp.group.prev(), repeating)
bind("SUPER + Comma",           hl.dsp.group.toggle())
bind("SUPER + U",               hl.dsp.window.move({ out_of_group = true }))
bind("SUPER + SHIFT + Comma",   hl.dsp.group.lock())

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. dir,         hl.dsp.focus({ direction = dir }))
    bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

-- Resize the active window by 10% of its size
local function grow(x, y)
    return function()
        local w = hl.get_active_window()
        if w and w.size then
            hl.dispatch(hl.dsp.window.resize({ x = w.size.x * x / 100, y = w.size.y * y / 100, relative = true }))
        end
    end
end
bind({ "SUPER + Minus",         "SUPER + ALT + Left"  }, grow(-10, 0), repeating)
bind({ "SUPER + Equal",         "SUPER + ALT + Right" }, grow(10, 0),  repeating)
bind({ "SUPER + SHIFT + Minus", "SUPER + ALT + Up"    }, grow(0, -10), repeating)
bind({ "SUPER + SHIFT + Equal", "SUPER + ALT + Down"  }, grow(0, 10),  repeating)

bind({ "SUPER + Z", "SUPER + mouse:272" }, hl.dsp.window.drag(),   mouse)
bind({ "SUPER + X", "SUPER + mouse:273" }, hl.dsp.window.resize(), mouse)
bind("CTRL + SUPER + Backslash", hl.dsp.window.center())
bind("CTRL + SUPER + ALT + Backslash", function()   -- float-size it: 55% x 70% of the screen, centred
    local m = hl.get_active_monitor()
    if m then
        hl.dispatch(hl.dsp.window.resize({ x = math.floor(m.width * 0.55), y = math.floor(m.height * 0.7), relative = false }))
        hl.dispatch(hl.dsp.window.center())
    end
end)
bind("SUPER + P",           hl.dsp.window.pin())
bind("SUPER + F",           hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F",     hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + ALT + Space", hl.dsp.window.float())
bind({ "SUPER + Q", "SUPER + C" }, hl.dsp.window.close())

----------------------------------------------------------------
-- Apps
----------------------------------------------------------------
bind("SUPER + T",       exec(terminal))
bind("SUPER + Return",  exec(terminal))   -- local: kept from the old layout
bind("SUPER + W",       exec(browser))
bind("SUPER + E",       exec(fileExplorer))
bind("CTRL + ALT + V",  exec(audioSettings))

----------------------------------------------------------------
-- Utilities
----------------------------------------------------------------
-- local: Print keys keep the hyprshot binds you set up; Caelestia's own
-- picker is on SUPER+SHIFT+S as upstream.
bind("Print",           exec("hyprshot -o " .. shots .. " -m region"))
bind("SHIFT + Print",   exec("hyprshot -o " .. shots .. " -m window"))
bind("SUPER + Print",   exec("hyprshot -o " .. shots .. " -m output -m active"))
bind("SUPER + SHIFT + S",       global("screenshotFreeze"))
bind("SUPER + SHIFT + ALT + S", global("screenshot"))
bind("SUPER + SHIFT + C",       exec("hyprpicker -a"))                         -- needs hyprpicker
bind("SUPER + V",               exec("pkill fuzzel || caelestia clipboard"))     -- needs cliphist + fuzzel
bind("SUPER + ALT + V",         exec("pkill fuzzel || caelestia clipboard -d"))
bind("SUPER + Period",          exec("pkill fuzzel || caelestia emoji -p"))      -- needs fuzzel

----------------------------------------------------------------
-- Media, volume, brightness
----------------------------------------------------------------
bind({ "CTRL + SUPER + Space", "XF86AudioPlay", "XF86AudioPause" }, global("mediaToggle"), locked)
bind({ "CTRL + SUPER + Equal", "XF86AudioNext" },     global("mediaNext"), locked)
bind({ "CTRL + SUPER + Minus", "XF86AudioPrev" },     global("mediaPrev"), locked)
bind({ "CTRL + SUPER + Backspace", "XF86AudioStop" }, global("mediaStop"), locked)

bind({ "SUPER + SHIFT + M", "XF86AudioMute" }, exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
bind("XF86AudioMicMute",     exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
bind("XF86AudioRaiseVolume", exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 10%+"), locked_repeating)
bind("XF86AudioLowerVolume", exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%-"), locked_repeating)
bind("XF86MonBrightnessUp",   global("brightnessUp"),   locked)
bind("XF86MonBrightnessDown", global("brightnessDown"), locked)

-- local: plain suspend (no hibernate swap set up on this laptop)
bind("SUPER + SHIFT + L", exec("systemctl suspend"), locked)
