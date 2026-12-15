-- Performance profile for Intel Haswell-ULT (Dell Latitude E5440), 1366x768 iGPU.
-- Keeps the animation curves and decorations but cuts wasted fill rate
-- (blur passes, shadows, inactive opacity). Loaded last from hyprland.lua.

hl.config({
    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = false,
        shadow = { enabled = false, range = 0, render_power = 0, offset = "0 0", scale = 0 },
        blur = {
            enabled = true, size = 2, passes = 1, new_optimizations = true,
            noise = 0.02, contrast = 1, brightness = 1, popups = false,
        },
    },
})
