require("monitors")
require("autostart")
require("keybinds")

package.loaded["colors"] = nil
local ok, colors = pcall(require, "colors")
if not ok then
    colors = { primary = "38bdf8", outline = "8087a2" }
end

hl.env("QT_QPA_PLATFORMTHEME", "gtk3")

hl.config({
    general = {
        layout = "dwindle",

        gaps_in     = 6,
        gaps_out    = 6,
        border_size = 2,

        col = {
            active_border = "rgba(" .. colors.primary .. "ff)",
            inactive_border = "rgba(" .. colors.outline .. "ff)",
        },
    },

    decoration = {
        rounding         = 10,
        active_opacity   = 1.0,
        inactive_opacity = 0.85,

        blur = {
            enabled = true,
            size    = 8,
            passes  = 2,
        },
    },

    animations = {
        enabled = true,
    },

    cursor = {
        no_warps = true,
    },

    dwindle = {
        preserve_split = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})

hl.curve("mangoOpen",  { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("mangoClose", { type = "bezier", points = { {0.4, 0},  {1, 1} } })

hl.animation({ leaf = "windows",    enabled = true, speed = 2.6, bezier = "mangoOpen",  style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.0, bezier = "mangoClose", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 1.4, bezier = "mangoOpen" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2.6, bezier = "mangoOpen" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 2.0, bezier = "mangoClose" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.3, bezier = "mangoOpen",  style = "slide" })
hl.animation({ leaf = "layers",     enabled = true, speed = 2.6, bezier = "mangoOpen",  style = "popin 80%" })

hl.layer_rule({ name = "quickshell-slide", match = { namespace = "^quickshell$" }, animation = "slide" })

hl.layer_rule({ name = "quickshell-popup-fade", match = { namespace = "^quickshell-popup$" }, animation = "fade" })

hl.layer_rule({ name = "quickshell-dock", match = { namespace = "^quickshell-dock$" }, animation = "none" })

-- ignore_alpha is required: these are full-screen transparent layers, so
-- without it the compositor blurs the whole desktop when a popup opens.
for _, ns in ipairs({ "^quickshell$", "^quickshell-popup$", "^quickshell-dock$" }) do
    hl.layer_rule({ name = "blur-" .. ns, match = { namespace = ns }, blur = true, ignore_alpha = 0.1 })
end

hl.window_rule({
    name  = "float-picture-in-picture",
    match = { title = "^Picture-in-Picture$" },
    float = true,
})

hl.window_rule({
    name  = "float-portal-dialogs",
    match = { class = "^xdg-desktop-portal-gtk$" },
    float = true,
})
