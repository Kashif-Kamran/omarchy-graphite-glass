-- Change the default Omarchy look'n'feel.
-- https://wiki.hypr.land/Configuring/Basics/Variables/

hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 6,
		border_size = 2,
	},

	decoration = {
		rounding = 17,
		active_opacity = 0.93, -- window you are using
		inactive_opacity = 0.90, -- windows in the background
		fullscreen_opacity = 1.0,
		dim_special = 0.35, -- darken the normal workspace behind Super+S / Super+D (default 0.2)

		blur = {
			enabled = true,
			size = 7,
			passes = 1,
			vibrancy = 0.1696,
			brightness = 0.5, -- keeps the background from getting too dark/dull
			contrast = 1.2,
			special = true, -- frost the normal workspace behind special workspaces (Slack, ZenNotes)
		},
	},

	-- Ratio of the FIRST split on a workspace (1 -> 2 windows).
	-- The existing window keeps (default_split_ratio / 2) of the space.
	-- Nested splits are forced back to 50/50 by hypr-split-ratio-watch.
	--   1.50 -> 75.0 / 25.0
	--   1.25 -> 62.5 / 37.5   (CTRL ALT 3)
	--   1.00 -> 50.0 / 50.0   <- current (CTRL ALT 2)
	dwindle = {
		default_split_ratio = 1.0,
	},
})

-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "easeOutQuint", style = "popin 80%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "easeOutQuint", style = "popin 80%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "easeOutQuint", style = "popin 80%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slidevert" })

-- Notch blur lives in the kashif.notch plugin (hypr/notch.lua).

-- kashif: Bibata-Modern-Ice cursor (~/.local/share/icons; from ~/Downloads/Bibata-Modern-Ice.tar.xz).
-- Was in hyprland.conf before the Lua config; size stays Omarchy's 24.
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")

-- kashif: software cursor, so the pointer is drawn into every frame and shows up
-- when sharing the screen in meetings (a hardware cursor can be left out of captures).
hl.config({ cursor = { no_hardware_cursors = true } })

-- kashif: SF Pro for Omarchy popups (menu, clipboard, emojis, polkit); the bar font follows `omarchy font set`
hl.env("OMARCHY_MENU_FONT", "SF Pro Text")

-- kashif: frosted glass for Chrome and Slack, matching the Glasshouse theme's VS Code
-- rule (themes/glasshouse/looknfeel.lua owns VS Code). Chromium/Electron can't make
-- only their background transparent (foot can), so the whole window fades a little
-- and the blur behind does the rest. Overrides Omarchy's opaque-browser rule.
-- YouTube tabs stay solid for video; fullscreen is always solid.
o.window(
	{ class = "^(google-chrome|Slack|slack)$" },
	{ tag = "-default-opacity", opacity = "0.86 override 0.86 override" }
)
o.window({ class = "^google-chrome$", title = ".*YouTube.*" }, { opacity = "1.0 override 0.985 override" })

-- Notes apps: same glass. Legibility comes from their dark Glasshouse themes
-- (~/.config/zennotes/themes/glasshouse, omarchy/themes/glasshouse/obsidian.css).
-- Obsidian's class is md.obsidian.Obsidian, not plain "obsidian".
o.window(
	{ class = "^(zennotes|md\\.obsidian\\.Obsidian)$" },
	{ tag = "-default-opacity", opacity = "0.90 override 0.86 override" }
)
