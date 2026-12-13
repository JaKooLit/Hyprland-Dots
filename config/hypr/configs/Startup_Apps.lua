local configDir = os.getenv("HOME") .. "/.config/hypr"
local scriptsDir = configDir .. "/scripts"
local installSettings = require("configs.InstallSettings")

local function startIfAvailable(command)
	hl.exec_cmd("if command -v " .. command .. " >/dev/null 2>&1; then exec " .. command .. "; fi")
end

hl.on("hyprland.start", function()
	hl.exec_cmd("hyprpm reload -n")
	hl.exec_cmd("awww-daemon --format xrgb")
	-- D-Bus and the user service manager activate the portal backends on demand.
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
	local polkit = installSettings.nixos and "Polkit-NixOS.sh" or "Polkit.sh"
	hl.exec_cmd('"$HOME/.config/hypr/scripts/' .. polkit .. '"')
	hl.exec_cmd('"$HOME/.config/hypr/initial-boot.sh"')
	hl.exec_cmd("hyprctl setcursor 'BreezeX-Light' '30'")
	hl.exec_cmd("if command -v nm-tray >/dev/null 2>&1; then exec nm-tray; elif command -v nm-applet >/dev/null 2>&1; then exec nm-applet --indicator; fi")
	hl.exec_cmd("waybar")
	hl.exec_cmd("swaync")
	hl.exec_cmd("if command -v qs >/dev/null 2>&1; then exec qs -c overview; elif command -v ags >/dev/null 2>&1; then exec ags; fi")
	hl.exec_cmd("hypridle")
	hl.exec_cmd(scriptsDir .. "/Hyprsunset.sh init")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd(scriptsDir .. "/KeybindsLayoutInit.sh")
	startIfAvailable("blueman-applet")
	startIfAvailable("rog-control-center")
	startIfAvailable("protonvpn-app")
	-- The indicator activates org.kde.kdeconnect through D-Bus.
	startIfAvailable("kdeconnect-indicator")
end)
