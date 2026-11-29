-- ╔════════════════════════════════════════════════════════════════╗
-- ║  Bindings — HJKL Navigation Workflow                           ║
-- ║  SUPER = focus | +SHIFT = move | +CTRL = resize | +ALT = swap  ║
-- ║  Defaults handled by omarchy — we only override/extend here    ║
-- ╚════════════════════════════════════════════════════════════════╝
-- See current bindings: omarchy menu keybindings --print

-- ── Unbind defaults that conflict ─────────────────────────────
for _, key in ipairs({ "H", "J", "K", "L" }) do
  for _, mods in ipairs({ "SUPER", "SUPER + SHIFT", "SUPER + CTRL", "SUPER + ALT", "SUPER + SHIFT + ALT" }) do
    hl.unbind(mods .. " + " .. key)
  end
end
for _, key in ipairs({
  "SUPER + W", "SUPER + LEFT", "SUPER + RIGHT", "SUPER + UP", "SUPER + DOWN",
  "SUPER + Q", "SUPER + B", "SUPER + I", "SUPER + S", "SUPER + D", "SUPER + O",
  "SUPER + F", "SUPER + CTRL + F", "SUPER + ALT + F", "SUPER + X", "SUPER + C", "SUPER + Z",
  "SUPER + SHIFT + SLASH", "SUPER + SHIFT + A",
  "SUPER + period", "SUPER + comma",               -- comma was: dismiss notification
  "SUPER + SHIFT + period", "SUPER + SHIFT + comma",
  "SUPER + ALT + period", "SUPER + ALT + comma",
  "SUPER + ALT + Z", "SUPER + ALT + X",
  "CTRL + ALT + 1", "CTRL + ALT + 2", "CTRL + ALT + 3", "CTRL + ALT + A",
}) do
  hl.unbind(key)
end

-- ── Focus / Move / Resize / Swap: HJKL ───────────────────────
local dirs = { H = { "l", "Left" }, J = { "d", "Down" }, K = { "u", "Up" }, L = { "r", "Right" } }
local resize = { H = { -25, 0 }, J = { 0, 25 }, K = { 0, -25 }, L = { 25, 0 } }
for key, d in pairs(dirs) do
  o.bind("SUPER + " .. key, "Focus " .. d[2], hl.dsp.focus({ direction = d[1] }))
  o.bind("SUPER + SHIFT + " .. key, "Move " .. d[2], hl.dsp.window.move({ direction = d[1] }))
  o.bind("SUPER + CTRL + " .. key, "Resize " .. d[2],
    hl.dsp.window.resize({ x = resize[key][1], y = resize[key][2], relative = true }), { repeating = true })
  o.bind("SUPER + ALT + " .. key, "Swap " .. d[2], hl.dsp.window.swap({ direction = d[1] }))
end

-- ── Close Window ──────────────────────────────────────────────
o.bind("SUPER + Q", "Close Window", hl.dsp.window.close())

-- ── Apps (SUPER + key) ────────────────────────────────────────
-- SUPER + RETURN (terminal in cwd) is already Omarchy's default.
o.bind("SUPER + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + I", "Cheatsheet", "omarchy-menu-keybindings")
o.bind("SUPER + SHIFT + SLASH", "Passwords", { launch = "1password" })

-- ── Focus app ─────────────────────────────────────────────────
o.bind("SUPER + C", "Focus VS Code", hl.dsp.focus({ window = "class:code" }))
o.bind("SUPER + Z", "Focus Chrome", hl.dsp.focus({ window = "class:google-chrome" }))

-- ── Special Workspaces (toggle) ───────────────────────────────
-- Dashboard: a tap on Caps Lock. kanata sends F13 (keycode 191); see ~/.config/kanata/kanata.kbd
o.bind("SUPER + S", "Toggle Slack", hl.dsp.workspace.toggle_special("slack"))
o.bind("SUPER + D", "Toggle ZenNotes", hl.dsp.workspace.toggle_special("zennotes"))
o.bind("code:191", "Toggle Dashboard", "qs ipc -p ~/.config/hypr/dashboard/shell.qml call dashboard toggle")

-- ── Fullscreen ────────────────────────────────────────────────
o.bind("SUPER + F", "Full Width", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.bind("SUPER + CTRL + F", "True Fullscreen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- ── Pin: float the focused window and show it on every workspace (toggle) ──
o.bind("SUPER + SHIFT + A", "Toggle Pin", function()
  local w = hl.get_active_window()
  if not w then return end
  if w.pinned then
    hl.dispatch(hl.dsp.window.pin())
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
  else
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.pin())
  end
end)

-- ── Lock ──────────────────────────────────────────────────────
o.bind("SUPER + X", "Lock Screen", "omarchy-system-lock")

-- ── Workspace Navigation (1-3 always + occupied, no cycling) ──
local function step_workspace(dir)
  local current = hl.get_active_workspace().id
  local target
  for _, id in ipairs({ 1, 2, 3 }) do
    if (dir > 0 and id > current and (not target or id < target)) or (dir < 0 and id < current and (not target or id > target)) then target = id end
  end
  for _, ws in ipairs(hl.get_workspaces()) do
    local id = ws.id
    if id > 0 and ((dir > 0 and id > current and (not target or id < target)) or (dir < 0 and id < current and (not target or id > target))) then target = id end
  end
  if target then hl.dispatch(hl.dsp.focus({ workspace = tostring(target) })) end
end
o.bind("SUPER + period", "Next Workspace", function() step_workspace(1) end)
o.bind("SUPER + comma", "Prev Workspace", function() step_workspace(-1) end)

-- ── Move Window to Adjacent Workspace (1-3 only, no cycling) ──
o.bind("SUPER + SHIFT + period", "Move Window Right", function()
  local current = hl.get_active_workspace().id
  if current < 3 then hl.dispatch(hl.dsp.window.move({ workspace = tostring(current + 1) })) end
end)
o.bind("SUPER + SHIFT + comma", "Move Window Left", function()
  local current = hl.get_active_workspace().id
  if current > 1 then hl.dispatch(hl.dsp.window.move({ workspace = tostring(current - 1) })) end
end)

-- ── Group Navigation (switch between tabs in group) ───────────
o.bind("SUPER + ALT + period", "Next Group Tab", hl.dsp.group.next())
o.bind("SUPER + ALT + comma", "Prev Group Tab", hl.dsp.group.prev())

-- ── Mouse Buttons: Copy / Paste ───────────────────────────────
o.bind("mouse:275", "Mouse Copy", "wtype -M ctrl c -m ctrl")
o.bind("mouse:276", "Mouse Paste", "wtype -M ctrl v -m ctrl")

-- ── Layout Presets: CTRL ALT + number ─────────────────────────
-- Resizes the split the FOCUSED window belongs to; the older window gets ratio/2.
-- 1 shrinks the left, 3 shrinks the right (the big side is the one away from the key).
-- Keep CTRL ALT 2 in sync with dwindle.default_split_ratio in looknfeel.lua.
o.bind("CTRL + ALT + 1", "Layout 37.5/62.5", hl.dsp.layout("splitratio 0.75 exact"))
o.bind("CTRL + ALT + 2", "Layout 50/50 (default)", hl.dsp.layout("splitratio 1.0 exact"))
o.bind("CTRL + ALT + 3", "Layout 62.5/37.5", hl.dsp.layout("splitratio 1.25 exact"))

-- ── Zen Mode: centered window with padding ────────────────────
o.bind("SUPER + ALT + Z", "Zen mode on", "~/.local/bin/zen-gaps on")
o.bind("SUPER + ALT + X", "Zen mode off", "~/.local/bin/zen-gaps off")

-- ── OpenWhispr push-to-talk (was openwhispr-binds.conf) ───────
local openwhispr = "dbus-send --session --type=method_call --dest=com.openwhispr.App /com/openwhispr/App com.openwhispr.App."
o.bind("CTRL + ALT + A", nil, openwhispr .. "PttDown", { transparent = true })
o.bind("CTRL + ALT + A", nil, openwhispr .. "PttUp", { transparent = true, release = true })

-- ── Wi-Fi (TUI) ───────────────────────────────────────────────
hl.unbind("SUPER + SHIFT + W")   -- was: Omawrite
o.bind("SUPER + SHIFT + W", "Wi-Fi", { tui = "wlctl", focus = true })

-- ── Swap display roles: 1-3 <-> locked 10 (resolution untouched) ──
o.bind("SUPER + CTRL + ALT + M", "Swap display roles", "~/.local/bin/display-swap")

-- ── Notch + side panel (kashif.notch plugin): its keybindings and blur ──
local notch = os.getenv("HOME") .. "/.config/omarchy/plugins/kashif.notch/hypr/notch.lua"
local f = io.open(notch); if f then f:close(); dofile(notch) end   -- skipped if the plugin is removed

-- ── Float toggle: new floats open centered at a roomy size ─────
-- 1455x748 logical ≈ 91% x 83% of a 1600x900 (1080p @ 1.2) screen.
hl.unbind("SUPER + T")   -- was: Omarchy's plain float toggle
o.bind("SUPER + T", "Toggle window floating/tiling", function()
  local w = hl.get_active_window()
  if not w then return end
  hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
  if not w.floating then
    hl.dispatch(hl.dsp.window.resize({ x = 1455, y = 748 }))
    hl.dispatch(hl.dsp.window.center())
  end
end)

-- ── Pop out: float + pin, centered at the same roomy size ─────
hl.unbind("SUPER + O")   -- was: Omarchy's pop-out at 1300x900
o.bind("SUPER + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop 1455 748")

-- ── Aula F75 knob: turn = volume (Omarchy default), CTRL + turn = scroll, SHIFT + turn = brightness ──
-- Clockwise sends VolumeUp → scroll down; anticlockwise → scroll up. Needs ydotool + ydotool.service.
o.bind("CTRL + XF86AudioRaiseVolume", "Knob scroll down", "~/.local/bin/knob-scroll down", { repeating = true })
o.bind("CTRL + XF86AudioLowerVolume", "Knob scroll up", "~/.local/bin/knob-scroll up", { repeating = true })
o.bind("SHIFT + XF86AudioRaiseVolume", "Knob brightness up", "omarchy-brightness-display +5%", { locked = true, repeating = true })
o.bind("SHIFT + XF86AudioLowerVolume", "Knob brightness down", "omarchy-brightness-display 5%-", { locked = true, repeating = true })
