#!/bin/bash
# Graphite Glass for Omarchy: installs the theme and the notch, notifications and lock plugins
# with Omarchy's own installers. Safe to run again: installed parts are skipped.
#
#   curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/install.sh | bash
#
# Pick parts with flags: --theme --notch --lock (default: all of them).
set -euo pipefail

GH="https://github.com/Kashif-Kamran"
RAW="https://raw.githubusercontent.com/Kashif-Kamran"
PLUGINS="$HOME/.config/omarchy/plugins"
HYPR="$HOME/.config/hypr/hyprland.lua"

command -v omarchy >/dev/null || { echo "Graphite Glass needs Omarchy 4.x (https://omarchy.org)."; exit 1; }

want_theme=0 want_notch=0 want_lock=0
for arg in "$@"; do
  case $arg in
  --theme) want_theme=1 ;;
  --notch) want_notch=1 ;;
  --lock) want_lock=1 ;;
  *) echo "unknown option: $arg (use --theme, --notch, --lock)"; exit 1 ;;
  esac
done
(( want_theme + want_notch + want_lock )) || want_theme=1 want_notch=1 want_lock=1

add_plugin() { # <repo> <plugin id>
  if [[ -d $PLUGINS/$2 ]]; then
    echo "$2 is already installed, skipping (update it with: omarchy plugin update $2)"
  else
    omarchy plugin add "$GH/$1" --yes
  fi
}

if (( want_theme )); then
  echo "==> Graphite Glass theme"
  omarchy theme install "$GH/omarchy-graphite-glass-theme"

  # Omarchy drops a cloned theme's hyprland.lua (it can run code), so fetch the glass
  # borders, blur and shadows into your own config and load them after everything else.
  curl -fsSLo "$HOME/.config/hypr/graphite-glass.lua" "$RAW/omarchy-graphite-glass-theme/main/hyprland.lua"
  if ! grep -q "hypr/graphite-glass.lua" "$HYPR" 2>/dev/null; then
    cp "$HYPR" "$HYPR.bak.$(date +%s)"
    cat >>"$HYPR" <<'EOF'

-- Graphite Glass theme: glass borders, blur and shadows (added by the omarchy-graphite-glass installer)
local graphite_glass = os.getenv("HOME") .. "/.config/hypr/graphite-glass.lua"
local ff = io.open(graphite_glass); if ff then ff:close(); dofile(graphite_glass) end
EOF
  fi
  hyprctl reload >/dev/null || true
fi

if (( want_notch )); then
  echo "==> Notch bar + notifications"
  add_plugin omarchy-notch-notifications kashif.notifications
  add_plugin omarchy-notch kashif.notch
  bash "$PLUGINS/kashif.notch/install.sh"
fi

if (( want_lock )); then
  echo "==> Glass lock screen"
  add_plugin omarchy-glass-lock kashif.lock
  omarchy plugin enable kashif.lock
  omarchy plugin disable omarchy.lock || true
fi

echo "Graphite Glass is installed. Lock with SUPER+CTRL+L, open the side panel with SUPER+A."
