#!/bin/bash
# Removes Graphite Glass: the theme, the notch, notifications and lock plugins, and the
# lines install.sh added to your Hyprland config. Restores Omarchy's own bar,
# notifications, OSD and lock screen. Safe to run again.
#
#   curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/uninstall.sh | bash
#
# Anything that is a symlink (a development checkout) is unlinked from Omarchy but its
# files are left alone.
set -euo pipefail

THEMES="$HOME/.config/omarchy/themes"
PLUGINS="$HOME/.config/omarchy/plugins"
HYPR="$HOME/.config/hypr/hyprland.lua"
BINDINGS="$HOME/.config/hypr/bindings.lua"
FALLBACK_THEME="${FALLBACK_THEME:-tokyo-night}"

command -v omarchy >/dev/null || { echo "Omarchy not found; nothing to undo."; exit 0; }

backup_once() { [[ -f $1 ]] && cp "$1" "$1.bak.$(date +%s)"; }

echo "==> Restoring Omarchy's bar, notifications, OSD and lock screen"
for p in omarchy.bar omarchy.notifications omarchy.osd omarchy.lock; do
  omarchy plugin enable "$p" >/dev/null 2>&1 || true
done

echo "==> Removing plugins"
for p in kashif.notch kashif.notifications kashif.lock; do
  if [[ -L $PLUGINS/$p ]]; then
    omarchy plugin disable "$p" >/dev/null 2>&1 || true
    rm "$PLUGINS/$p"
    echo "Unlinked $p (symlink; its files are untouched)"
  elif [[ -d $PLUGINS/$p ]]; then
    omarchy plugin remove "$p" --yes
  fi
done

echo "==> Removing Hyprland additions"
if grep -q "kashif.notch/hypr/notch.lua" "$BINDINGS" 2>/dev/null; then
  backup_once "$BINDINGS"
  sed -i '/Notch + side panel (kashif.notch plugin)/d; /kashif\.notch\/hypr\/notch\.lua/d; /io\.open(notch)/d' "$BINDINGS"
fi
if grep -q "hypr/graphite-glass.lua" "$HYPR" 2>/dev/null; then
  backup_once "$HYPR"
  sed -i '/Graphite Glass theme: glass borders/d; /hypr\/graphite-glass\.lua/d; /io\.open(graphite_glass)/d' "$HYPR"
fi
rm -f "$HOME/.config/hypr/graphite-glass.lua"

echo "==> Removing the theme"
if [[ $(omarchy theme current 2>/dev/null) == "Graphite Glass" ]]; then
  omarchy theme set "$FALLBACK_THEME"
fi
if [[ -L $THEMES/graphite-glass ]]; then
  rm "$THEMES/graphite-glass"
  echo "Unlinked the theme (symlink; its files are untouched)"
else
  rm -rf "$THEMES/graphite-glass"
fi

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true
echo "Graphite Glass is removed. Backups of edited files end in .bak.<timestamp>."
