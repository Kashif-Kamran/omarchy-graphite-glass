-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Laptop is 1080p; Omarchy's "auto" picks 1.5, which looks zoomed in.
hl.env("GDK_SCALE", "2")
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.2 })
-- Externals: let Hyprland pick scale from resolution/DPI (4K gets ~2, 1080p gets 1).
-- Fine-tune live with SUPER+/ (up) and SUPER+ALT+/ (down).

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.6 })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto-left", scale = 1.2 })
-- 4K TV is so large its DPI looks low, so "auto" picks 1 (tiny text). Pin it.
hl.monitor({ output = "desc:XXX Beyond TV 0x00010000", mode = "preferred", position = "auto-up", scale = 2 })

-- Workspace layout. Default: laptop = 1-3, external = locked 10.
-- SUPER+CTRL+ALT+M (~/.local/bin/display-swap) flips it via this flag file.
local swap_flag = io.open(os.getenv("HOME") .. "/.local/state/hypr/displays-swapped", "r")
if swap_flag then swap_flag:close() end
local multi = swap_flag and "HDMI-A-1" or "eDP-1"
local single = swap_flag and "eDP-1" or "HDMI-A-1"

-- 1-9 all belong to the "main" display, so SUPER+1..9 always land there.
for i = 1, 9 do
  hl.workspace_rule({ workspace = tostring(i), monitor = multi, default = (i == 2) or nil })
end
hl.workspace_rule({ workspace = "10", monitor = single, default = true })
