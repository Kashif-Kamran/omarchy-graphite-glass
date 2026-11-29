#!/bin/bash
# Removes everything the Graphite Glass installer put on this system: the theme and its
# wallpapers, the notch, notifications and lock plugins, the lines it added to your
# config, and the config files it synced (your own versions are put back, files it
# created are deleted). Restores Omarchy's bar, notifications, OSD and lock screen.
#
#   curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/uninstall.sh | bash
#
#   bash uninstall.sh notch lock    # remove only some parts
#
# A symlink (a development checkout) is unlinked from Omarchy, never deleted through.
set -euo pipefail

SRC="$HOME/.local/share/omarchy-graphite-glass"
STATE_DIR="$HOME/.local/state/omarchy-graphite-glass"
COMPONENTS="$STATE_DIR/components" MANIFEST="$STATE_DIR/files" ORIG="$STATE_DIR/originals"
CFG="$HOME/.config"
THEMES="$CFG/omarchy/themes" PLUGINS="$CFG/omarchy/plugins"
FALLBACK_THEME="${FALLBACK_THEME:-tokyo-night}"
MARK="added by the omarchy-graphite-glass installer"

ALL=(theme notch lock hypr shell terminals)
has() { local x; for x in "${@:2}"; do [[ $x == "$1" ]] && return 0; done; return 1; }
say() { printf '\n==> %s\n' "$*"; }

YES=0 PARTS=()
for a in "$@"; do
  case $a in
  --yes | -y) YES=1 ;;
  -h | --help) sed -n '2,12p' "$0"; exit 0 ;;
  *) has "$a" "${ALL[@]}" || { echo "unknown part '$a' (parts: ${ALL[*]})" >&2; exit 1; }; PARTS+=("$a") ;;
  esac
done
EVERYTHING=0
(( ${#PARTS[@]} )) || { PARTS=("${ALL[@]}"); EVERYTHING=1; }

command -v omarchy >/dev/null || { echo "Omarchy not found; nothing to undo."; exit 0; }

if (( ! YES )) && command -v gum >/dev/null && { : </dev/tty; } 2>/dev/null; then
  gum confirm "Remove Graphite Glass (${PARTS[*]}) from this system?" </dev/tty || exit 1
fi

# Drops the blank lines an appended block leaves at the end of a file.
trim_end() { sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$1"; }

# Puts back your version of every file a part synced, or deletes it if it was new.
restore_files() { # <part>
  [[ -f $MANIFEST ]] || return 0
  local part path
  while IFS=$'\t' read -r part path; do
    [[ $part == "$1" ]] || continue
    if [[ -e $ORIG$path ]]; then
      cp -p "$ORIG$path" "$path" && rm -f "$ORIG$path"
      echo "  restored $path"
    else
      rm -f "$path"
      rmdir -p --ignore-fail-on-non-empty "$(dirname "$path")" 2>/dev/null || true
      echo "  removed $path"
    fi
  done <"$MANIFEST"
  local rest
  rest=$(grep -v "^$1"$'\t' "$MANIFEST" || true)
  printf '%s' "${rest:+$rest$'\n'}" >"$MANIFEST"
}

remove_plugin() { # <id>
  local dir="$PLUGINS/$1"
  if [[ -L $dir ]]; then
    omarchy plugin disable "$1" >/dev/null 2>&1 || true
    rm "$dir"
    echo "  unlinked $1 (development link; its files are untouched)"
  elif [[ -d $dir ]]; then
    omarchy plugin remove "$1" --yes
  fi
}

# Config files first, so the lines below are taken out of whatever is left.
for part in hypr terminals shell; do
  has "$part" "${PARTS[@]}" || continue
  say "Restoring config files ($part)"
  restore_files "$part"
done

if has notch "${PARTS[@]}"; then
  say "Removing the notch and notifications"
  for p in omarchy.bar omarchy.notifications omarchy.osd; do omarchy plugin enable "$p" >/dev/null 2>&1 || true; done
  remove_plugin kashif.notch
  remove_plugin kashif.notifications
  b="$CFG/hypr/bindings.lua"
  if [[ -f $b ]] && grep -q "kashif.notch/hypr/notch.lua" "$b"; then
    sed -i '/Notch + side panel (kashif.notch plugin)/d; /kashif\.notch\/hypr\/notch\.lua/d; /io\.open(notch)/d' "$b"
    trim_end "$b"
  fi
fi

if has lock "${PARTS[@]}"; then
  say "Removing the lock screen"
  omarchy plugin enable omarchy.lock >/dev/null 2>&1 || true
  remove_plugin kashif.lock
fi

if has theme "${PARTS[@]}"; then
  say "Removing the theme"
  if [[ $(omarchy theme current 2>/dev/null) == "Graphite Glass" ]]; then omarchy theme set "$FALLBACK_THEME"; fi
  if [[ -L $THEMES/graphite-glass ]]; then
    rm "$THEMES/graphite-glass"
    echo "  unlinked the theme (development link; its files are untouched)"
  else
    rm -rf "$THEMES/graphite-glass"
  fi
  rm -f "$CFG/hypr/graphite-glass.lua"
  # The marked lines the installer added: a comment plus the two lines after it.
  for f in "$CFG/hypr/hyprland.lua" "$CFG/foot/foot.ini"; do
    [[ -f $f ]] && grep -qF "$MARK" "$f" && sed -i "/$MARK/,+2d" "$f" && trim_end "$f"
  done
fi

# Forget what was removed; with nothing left, remove the installer's own files too.
if [[ -f $COMPONENTS ]]; then
  rest=$(grep -vxF -f <(printf '%s\n' "${PARTS[@]}") "$COMPONENTS" || true)
  printf '%s' "${rest:+$rest$'\n'}" >"$COMPONENTS"
fi
if [[ -z ${GG_KEEP_STATE:-} ]] && { (( EVERYTHING )) || [[ ! -s $COMPONENTS ]]; }; then
  rm -rf "$STATE_DIR" "$SRC"
fi

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true
say "Removed: ${PARTS[*]}"
