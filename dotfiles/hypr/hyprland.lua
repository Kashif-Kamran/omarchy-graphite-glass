-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
-- Load the theme's hyprland.lua again after the personal look'n'feel, so the theme
-- (e.g. glasshouse's glass borders) wins over hypr/looknfeel.lua.
-- (dofile, not require: require would return the copy Omarchy already ran.)
local theme_hypr = os.getenv("HOME") .. "/.local/state/omarchy/current/theme/hyprland.lua"
local tf = io.open(theme_hypr); if tf then tf:close(); dofile(theme_hypr) end
-- My foot.ini makes only the terminal background translucent, so keep terminal
-- windows themselves opaque: text never fades with the glass.
o.window({ tag = "terminal" }, { opacity = "1.0 override 1.0 override" })
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Graphite Glass theme: glass look (added by the omarchy-graphite-glass installer)
local graphite_glass = os.getenv("HOME") .. "/.config/hypr/graphite-glass.lua"
local ff = io.open(graphite_glass); if ff then ff:close(); dofile(graphite_glass) end
