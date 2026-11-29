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
# Safe to run any number of times, also after an interrupted run: whatever is already
# gone is skipped and the rest is removed. Each part runs on its own, so one failing
# part doesn't stop the others. A symlink (a development checkout) is unlinked from
# Omarchy, never deleted through.
set -euo pipefail

SRC="$HOME/.local/share/omarchy-graphite-glass"
STATE_DIR="$HOME/.local/state/omarchy-graphite-glass"
COMPONENTS="$STATE_DIR/components" WANTED="$STATE_DIR/wanted" MANIFEST="$STATE_DIR/files" ORIG="$STATE_DIR/originals"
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
  -h | --help) sed -n '2,15p' "$0"; exit 0 ;;
  *) a=${a#--}; has "$a" "${ALL[@]}" || { echo "unknown part '$a' (parts: ${ALL[*]})" >&2; exit 1; }; has "$a" "${PARTS[@]}" || PARTS+=("$a") ;;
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

# Takes out the marked block the installer appended (a comment plus the two lines after it).
remove_marked() { # <file>
  [[ -f $1 ]] && grep -qF "$MARK" "$1" || return 0
  sed -i "/$MARK/,+2d" "$1"
  trim_end "$1"
  echo "  took the installer's lines out of $1"
}

# Puts back your version of every file a part synced, or deletes it if the installer
# created it. Repeatable: a file already put back or already deleted is left as it is.
restore_files() { # <part>
  [[ -f $MANIFEST ]] || { echo "  nothing to restore"; return 0; }
  local part path kind n=0
  while IFS=$'\t' read -r part path kind; do
    [[ $part == "$1" && -n $path ]] || continue
    n=$((n + 1))
    # Manifests from before the third column: having a saved copy means it was yours.
    [[ -n $kind ]] || { [[ -e $ORIG$path ]] && kind=orig || kind=new; }
    if [[ $kind == orig ]]; then
      if [[ -e $ORIG$path ]]; then
        mkdir -p "$(dirname "$path")"
        cp -p "$ORIG$path" "$path"
        echo "  restored $path"
      fi
    elif [[ -e $path ]]; then
      rm -f "$path"
      rmdir -p --ignore-fail-on-non-empty "$(dirname "$path")" 2>/dev/null || true
      echo "  removed $path"
    fi
  done <"$MANIFEST"
  (( n )) || echo "  nothing to restore"

  # Only now forget them: an interrupted run still knows what to put back next time.
  local keep
  keep=$(awk -F'\t' -v p="$1" '$1 != p' "$MANIFEST")
  printf '%s' "${keep:+$keep$'\n'}" >"$MANIFEST.tmp" && mv "$MANIFEST.tmp" "$MANIFEST"
}

remove_plugin() { # <id>
  local dir="$PLUGINS/$1"
  if [[ -L $dir ]]; then
    omarchy plugin disable "$1" >/dev/null 2>&1 || true
    rm "$dir"
    echo "  unlinked $1 (development link; its files are untouched)"
  elif [[ -e $dir ]]; then
    omarchy plugin remove "$1" --yes || rm -rf "$dir"
    echo "  removed $1"
  else
    echo "  $1 is not installed"
  fi
}

part_hypr() { restore_files hypr; }
part_terminals() { restore_files terminals; }
part_shell() { restore_files shell; }

part_notch() {
  for p in omarchy.bar omarchy.notifications omarchy.osd; do omarchy plugin enable "$p" >/dev/null 2>&1 || true; done
  remove_plugin kashif.notch
  remove_plugin kashif.notifications
  local b="$CFG/hypr/bindings.lua"
  if [[ -f $b ]] && grep -q "kashif.notch/hypr/notch.lua" "$b"; then
    sed -i '/Notch + side panel (kashif.notch plugin)/d; /kashif\.notch\/hypr\/notch\.lua/d; /io\.open(notch)/d' "$b"
    trim_end "$b"
    echo "  took the notch shortcuts out of $b"
  fi
}

part_lock() {
  omarchy plugin enable omarchy.lock >/dev/null 2>&1 || true
  remove_plugin kashif.lock
}

part_theme() {
  if [[ $(omarchy theme current 2>/dev/null) == "Graphite Glass" ]]; then
    omarchy theme set "$FALLBACK_THEME" || echo "  couldn't switch to $FALLBACK_THEME; pick another theme with: omarchy theme set <name>"
  fi
  local t="$THEMES/graphite-glass"
  if [[ -L $t ]]; then
    rm "$t"
    echo "  unlinked the theme (development link; its files are untouched)"
  elif [[ -e $t ]]; then
    rm -rf "$t"
    echo "  removed the theme"
  else
    echo "  the theme is not installed"
  fi
  rm -f "$CFG/hypr/graphite-glass.lua"
  remove_marked "$CFG/hypr/hyprland.lua"
  remove_marked "$CFG/foot/foot.ini"
}

# Runs one part in a subshell with errors on, so a failure stops that part only.
FAILED=()
run_part() { # <part>
  say "Removing $1"
  local rc
  set +e
  (set -e; "part_$1")
  rc=$?
  set -e
  if (( rc )); then echo "  !! $1 failed (exit $rc); the other parts carry on"; FAILED+=("$1"); fi
}

# Config files first, so the lines below are taken out of whatever is left.
for p in hypr terminals shell notch lock theme; do has "$p" "${PARTS[@]}" && run_part "$p"; done

# Forget the parts that are gone; once nothing is left, remove the installer's own files.
DONE=()
for p in "${PARTS[@]}"; do has "$p" "${FAILED[@]}" || DONE+=("$p"); done
for f in "$COMPONENTS" "$WANTED"; do
  [[ -f $f ]] && (( ${#DONE[@]} )) || continue
  rest=$(grep -vxF -f <(printf '%s\n' "${DONE[@]}") "$f" || true)
  printf '%s' "${rest:+$rest$'\n'}" >"$f"
done
if [[ -z ${GG_KEEP_STATE:-} ]] && (( ${#FAILED[@]} == 0 )) && { (( EVERYTHING )) || [[ ! -s $COMPONENTS ]]; }; then
  rm -rf "$STATE_DIR" "$SRC"
fi

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true

if (( ${#FAILED[@]} )); then
  say "Finished with problems in: ${FAILED[*]}"
  echo "Run the uninstaller again to retry; whatever is already removed is skipped."
  exit 1
fi
say "Removed: ${PARTS[*]}"
