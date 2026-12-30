-- Hyprland 0.57 config mirroring ~/.config/niri/config.kdl

local mod = "SUPER"
local function b(keys, dsp, flags) hl.bind(mod .. " + " .. keys, dsp, flags) end
local L = hl.dsp.layout

---- OUTPUT ----
hl.monitor({
	output = "desc:Samsung Electric Company Odyssey G95NC HNTWC01756", -- by model, survives port changes
	mode = "preferred",
	position = "0x0",
	scale = 1.2,
	-- Fullscreen HDR apps switch to HDR automatically (0.55+). For HDR on the whole desktop, uncomment:
	bitdepth = 10, cm = "hdr", sdrbrightness = 0.7, sdrsaturation = 1.0, sdr_max_luminance = 180,
})

---- AUTOSTART ----
-- hyprsnow comes from mise (cargo backend); the shim works without mise on Hyprland's PATH
local snow = "$HOME/.local/share/mise/shims/hyprsnow --intensity 1 --max-opacity 0.6"

hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd --all") -- portals/screencast need this
	hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
	-- snow only Dec 20 - 25 (MMDD 1220-1225); `test` not `[`: exec reads a leading [...] as window rules
	hl.exec_cmd('d=$(date +%m%d); test "$d" -ge 1220 && test "$d" -le 1225 && ' .. snow)
end)

---- LOOK / LAYOUT (niri: gaps 16, focus ring 4, no border, no shadow, no rounding) ----
hl.config({
	input = {
		kb_layout = "",
		numlock_by_default = true,
		follow_mouse = 0, -- niri: focus does not follow the mouse
		touchpad = { tap_to_click = true, natural_scroll = true },
	},
	general = {
		gaps_in = 8, -- per side, so 16 between windows
		gaps_out = 16,
		border_size = 4,
		col = { active_border = "rgb(7aa2f7)", inactive_border = "rgb(1a1b26)" },
		layout = "scrolling",
	},
	decoration = {
		rounding = 0,
		shadow = { enabled = false },
	},
	scrolling = {
		column_width = 0.5,
		explicit_column_widths = "0.333, 0.5, 0.667",
		focus_fit_method = 1, -- fit, like center-focused-column "never"
		fullscreen_on_one_column = false,
		wrap_focus = false,
		wrap_swapcol = false,
	},
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
})

---- ANIMATIONS (speed is in 100ms units; Hyprland's defaults are ~5-7) ----
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "default" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "default" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "default", style = "slidevert" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 2, bezier = "default" })

---- WINDOW RULES ----
-- Ignore apps asking to open maximized (browsers/Electron remember it); Mod+M still maximizes
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })
-- Dialogs that don't declare a parent window (so Hyprland tiles them)
hl.window_rule({ match = { title = "^(Open|Save|Save As|Open File|Open Folder|Select.*|Choose.*|File Upload|Confirm.*|Preferences|Properties)$" }, float = true })
hl.window_rule({ match = { class = "^(org\\.pulseaudio\\.pavucontrol|xdg-desktop-portal-gtk|xdg-desktop-portal-gnome|org\\.kde\\.polkit-kde-authentication-agent-1)$" }, float = true })
hl.window_rule({ match = { class = "^dev\\.noctalia\\.Noctalia$" }, float = true, size = { 1080, 920 } })
hl.window_rule({ match = { class = "firefox$", title = "^Picture-in-Picture$" }, float = true })
hl.window_rule({ match = { class = "waterfox$", title = "^Picture-in-Picture$" }, float = true })

---- BINDS ----
b("T", hl.dsp.exec_cmd("ghostty"))
b("Return", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
b("ALT + L", hl.dsp.exec_cmd("noctalia msg session lock"))
b("SHIFT + S", hl.dsp.exec_cmd("pkill -x hyprsnow || " .. snow)) -- toggle snow

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), { repeating = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })

b("Q", hl.dsp.window.close())

-- focus / move: columns left-right, windows up-down (arrows and hjkl)
local dirs = {
	{ "left", "H", "l", "left" },
	{ "right", "L", "r", "right" },
	{ "up", "K", "u", "up" },
	{ "down", "J", "d", "down" },
}
for _, d in ipairs(dirs) do
	local arrow, vim, short, long = d[1], d[2], d[3], d[4]
	local horiz = short == "l" or short == "r"
	for _, k in ipairs({ arrow, vim }) do
		b(k, horiz and L("focus " .. short) or hl.dsp.focus({ direction = long }))
		b("CTRL + " .. k, horiz and L("swapcol " .. short) or hl.dsp.window.move({ direction = long }))
		b("SHIFT + " .. k, hl.dsp.focus({ monitor = short }))
		b("SHIFT + CTRL + " .. k, hl.dsp.window.move({ monitor = short }))
	end
end

-- workspaces (niri stacks them vertically; r+1 also reaches the empty one)
for _, k in ipairs({ "Page_Down", "U" }) do
	b(k, hl.dsp.focus({ workspace = "r+1" }))
	b("CTRL + " .. k, hl.dsp.window.move({ workspace = "r+1" }))
end
for _, k in ipairs({ "Page_Up", "I" }) do
	b(k, hl.dsp.focus({ workspace = "r-1" }))
	b("CTRL + " .. k, hl.dsp.window.move({ workspace = "r-1" }))
end
for i = 1, 9 do
	b(tostring(i), hl.dsp.focus({ workspace = i }))
	b("CTRL + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- mouse wheel
b("mouse_down", hl.dsp.focus({ workspace = "r+1" }))
b("mouse_up", hl.dsp.focus({ workspace = "r-1" }))
b("CTRL + mouse_down", hl.dsp.window.move({ workspace = "r+1" }))
b("CTRL + mouse_up", hl.dsp.window.move({ workspace = "r-1" }))
b("mouse_right", L("focus r"))
b("mouse_left", L("focus l"))
b("CTRL + mouse_right", L("swapcol r"))
b("CTRL + mouse_left", L("swapcol l"))
b("SHIFT + mouse_down", L("focus r"))
b("SHIFT + mouse_up", L("focus l"))
b("CTRL + SHIFT + mouse_down", L("swapcol r"))
b("CTRL + SHIFT + mouse_up", L("swapcol l"))
b("mouse:272", hl.dsp.window.drag(), { mouse = true })
b("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- columns
b("bracketleft", L("consume_or_expel prev"))
b("bracketright", L("consume_or_expel next"))
b("comma", L("consume"))
b("period", L("expel"))
b("R", L("colresize +conf"))
b("SHIFT + R", L("colresize -conf"))
b("F", L("colresize 1.0")) -- maximize-column (not a toggle: Mod+R to go back)
b("CTRL + F", L("fit expand"))
b("C", L("center"))
b("CTRL + C", L("fit visible"))
b("minus", L("colresize -0.1"))
b("equal", L("colresize +0.1"))
b("SHIFT + minus", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
b("SHIFT + equal", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))

b("M", hl.dsp.window.fullscreen({ mode = "maximized" }))
b("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
b("V", hl.dsp.window.float())
b("W", hl.dsp.group.toggle()) -- closest thing to tabbed columns

-- screenshots (same path as niri). Region select needs: pacman -S slurp
local shot = 'mkdir -p ~/Pictures/Screenshots && f=~/Pictures/Screenshots/"Screenshot from $(date "+%Y-%m-%d %H-%M-%S").png"'
hl.bind("Print", hl.dsp.exec_cmd(shot .. ' && grim -g "$(slurp)" "$f" && wl-copy < "$f"'))
hl.bind("CTRL + Print", hl.dsp.exec_cmd(shot .. ' && grim "$f" && wl-copy < "$f"'))
hl.bind("ALT + SHIFT + P", hl.dsp.exec_cmd(shot
	.. [[ && grim -g "$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')" "$f" && wl-copy < "$f"]]))

-- session
local quit = hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
b("SHIFT + E", quit)
hl.bind("CTRL + ALT + Delete", quit)
b("SHIFT + P", function()
	hl.timer(function() hl.dispatch(hl.dsp.dpms({ action = "disable" })) end, { timeout = 500, type = "oneshot" })
end)

-- For Noctalia Color templates (pcall: noctalia.lua only exists once noctalia has rendered it)
pcall(function() require("noctalia").apply_theme() end)
