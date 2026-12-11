hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + RETURN", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + M", hl.dsp.exit())
hl.bind("SUPER + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())
hl.bind("SUPER + Escape", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("SUPER + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + W", hl.dsp.exec_cmd(
    "QS_WALLPAPER_DIR=$HOME/Pictures/Wallpapers ~/.local/share/qs-wallpaper-picker/scripts/open_picker.sh"))

for _, b in ipairs({
    { "SUPER + SPACE", "launcher" },
    { "SUPER + V", "clipboard" },
    { "SUPER + N", "notifications" },
    { "SUPER + TAB", "overview" },
    { "SUPER + comma", "settings" },
    { "SUPER + SHIFT + comma", "quicksettings" },
    { "SUPER + A", "audio" },
    { "SUPER + C", "calendar" },
    { "SUPER + P", "power" },
    { "SUPER + B", "bluetooth" },
    { "SUPER + SHIFT + M", "media" },
    { "SUPER + SHIFT + D", "dashboard" },
}) do
    hl.bind(b[1], hl.dsp.exec_cmd("qs ipc call " .. b[2] .. " toggle"))
end

for _, d in ipairs({ { "+1", "Page_Down" }, { "-1", "Page_Up" } }) do
    hl.bind("SUPER + " .. d[2], hl.dsp.focus({ workspace = d[1] }))
    hl.bind("SUPER + SHIFT + " .. d[2], hl.dsp.window.move({ workspace = d[1] }))
end

for _, d in ipairs({
    { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" },
    { "left", "left" }, { "right", "right" }, { "up", "up" }, { "down", "down" },
}) do
    hl.bind("SUPER + " .. d[1], hl.dsp.focus({ direction = d[2] }))
    hl.bind("SUPER + SHIFT + " .. d[1], hl.dsp.window.swap({ direction = d[2] }))
end

for _, d in ipairs({
    { "h", -50, 0 }, { "l", 50, 0 }, { "j", 0, 50 }, { "k", 0, -50 },
    { "left", -50, 0 }, { "right", 50, 0 }, { "down", 0, 50 }, { "up", 0, -50 },
}) do
    hl.bind("SUPER + CTRL + " .. d[1], hl.dsp.window.resize({ x = d[2], y = d[3] }))
end

for i = 1, 9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + CTRL + mouse:273", hl.dsp.window.close())

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.gesture({
        fingers = 2,
        direction = dir,
        action = function() hl.dispatch(hl.dsp.focus({ direction = dir })) end,
    })
end

for _, b in ipairs({
    { "XF86AudioRaiseVolume", "wpctl set-volume -l 1.0 @DEFAULT_SINK@ 5%+" },
    { "XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_SINK@ 5%-" },
    { "XF86AudioMute", "wpctl set-mute @DEFAULT_SINK@ toggle" },
    { "XF86AudioMicMute", "wpctl set-mute @DEFAULT_SOURCE@ toggle" },
    { "SHIFT + XF86AudioMute", "wpctl set-mute @DEFAULT_SOURCE@ toggle" },
    { "XF86AudioNext", "playerctl next" },
    { "XF86AudioPrev", "playerctl previous" },
    { "XF86AudioPlay", "playerctl play-pause" },
    { "XF86MonBrightnessUp", "brightnessctl s +2% && qs ipc call osd brightness" },
    { "SHIFT + XF86MonBrightnessUp", "brightnessctl s 100% && qs ipc call osd brightness" },
    { "XF86MonBrightnessDown", "brightnessctl s 2%- && qs ipc call osd brightness" },
    { "SHIFT + XF86MonBrightnessDown", "brightnessctl s 1% && qs ipc call osd brightness" },
}) do
    hl.bind(b[1], hl.dsp.exec_cmd(b[2]), { locked = true })
end

for _, b in ipairs({
    { "Print", "screen" },
    { "SHIFT + Print", "region" },
    { "SUPER + SHIFT + s", "region" },
    { "SUPER + SHIFT + w", "window" },
    { "CTRL + Print", "output" },
}) do
    hl.bind(b[1], hl.dsp.exec_cmd("qs ipc call capture " .. b[2]))
end
hl.bind("SUPER + SHIFT + r", hl.dsp.exec_cmd("qs ipc call capture record"))
