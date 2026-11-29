#!/bin/bash
# Graphite Glass for Omarchy. Pick what to set up from a checklist; run it again any
# time to update what you have, add parts, or remove parts you untick.
#
#   curl -fsSL https://raw.githubusercontent.com/Kashif-Kamran/omarchy-graphite-glass/main/install.sh | bash
#
#   bash install.sh theme notch     # choose parts without the checklist
#   bash install.sh --all           # everything
#   bash install.sh --yes           # no questions: reuse your last choice (or the defaults)
#
# Safe to run any number of times, also after an interrupted run: every step checks
# what is already there, installs what is missing and updates what is not. Each part
# runs on its own, so one failing part (say, no network) doesn't stop the others.
#
# What it remembers lives in ~/.local/state/omarchy-graphite-glass:
#   components   the parts that are installed
#   wanted       the parts you picked last time (a re-run retries any that failed)
#   files        every config file it wrote: part<TAB>path<TAB>orig|new
#                (orig = it replaced your file, new = it created the file)
#   originals/   your version of each replaced file, put back by uninstall.sh
set -euo pipefail

GH="https://github.com/Kashif-Kamran"
RAW="https://raw.githubusercontent.com/Kashif-Kamran"
SRC="$HOME/.local/share/omarchy-graphite-glass"
STATE_DIR="$HOME/.local/state/omarchy-graphite-glass"
COMPONENTS="$STATE_DIR/components" WANTED="$STATE_DIR/wanted" MANIFEST="$STATE_DIR/files" ORIG="$STATE_DIR/originals"
CFG="$HOME/.config"
THEMES="$CFG/omarchy/themes" PLUGINS="$CFG/omarchy/plugins" HYPR="$CFG/hypr/hyprland.lua"
STAMP=$(date +%s)
# Lines added inside your own files start with this marker, so they're added once
# and uninstall.sh can find them.
MARK="added by the omarchy-graphite-glass installer"

ALL=(theme notch lock hypr shell terminals)
declare -A INFO=(
  [theme]="Graphite Glass theme - glass windows and colours and 9 wallpapers"
  [notch]="Notch bar - launcher and control centre and side panel and notifications"
  [lock]="Glass lock screen"
  [hypr]="My Hyprland setup - shortcuts and look and input (not monitors)"
  [shell]="My Omarchy bar layout and menu and hooks (needs notch and lock)"
  [terminals]="My terminals and prompt - foot kitty ghostty alacritty btop starship"
)
DEFAULT=(theme notch lock)

say() { printf '\n==> %s\n' "$*"; }
die() { echo "install.sh: $*" >&2; exit 1; }
has() { local x; for x in "${@:2}"; do [[ $x == "$1" ]] && return 0; done; return 1; }
can_ask() { command -v gum >/dev/null && { : </dev/tty; } 2>/dev/null; }
YES=0
confirm() { (( YES )) || ! can_ask || gum confirm "$1" </dev/tty; }

command -v omarchy >/dev/null || die "Graphite Glass needs Omarchy 4.x (https://omarchy.org)."
command -v git >/dev/null || die "git is missing"

# ── What to do ────────────────────────────────────────────────
PICK=()
for a in "$@"; do
  case $a in
  --all) PICK=("${ALL[@]}") ;;
  --yes | -y) YES=1 ;;
  -h | --help) sed -n '2,20p' "$0"; exit 0 ;;
  *) a=${a#--}; has "$a" "${ALL[@]}" || die "unknown part '$a' (parts: ${ALL[*]})"; has "$a" "${PICK[@]}" || PICK+=("$a") ;;
  esac
done

read_parts() { [[ -f $1 ]] && grep -xE "$(IFS='|'; echo "${ALL[*]}")" "$1" || true; }
PREV=() LAST=()
mapfile -t PREV < <(read_parts "$COMPONENTS")
mapfile -t LAST < <(read_parts "$WANTED")

if (( ${#PICK[@]} == 0 )); then
  preset=("${LAST[@]}")
  (( ${#preset[@]} )) || preset=("${PREV[@]}")
  (( ${#preset[@]} )) || preset=("${DEFAULT[@]}")
  if (( ! YES )) && can_ask; then
    labels=() selected=()
    for c in "${ALL[@]}"; do
      l="$c: ${INFO[$c]}"
      has "$c" "${PREV[@]}" && l+="  [installed]"
      labels+=("$l")
      has "$c" "${preset[@]}" && selected+=("$l")
    done
    header="Space toggles, Enter confirms. Installed parts are updated; unticked installed parts are removed."
    chosen=$(gum choose --no-limit --header "$header" --selected "$(IFS=,; echo "${selected[*]}")" "${labels[@]}" </dev/tty) || die "cancelled"
    while IFS= read -r l; do [[ -n $l ]] && PICK+=("${l%%:*}"); done <<<"$chosen"
  else
    PICK=("${preset[@]}")
  fi
fi

if has shell "${PICK[@]}"; then # shell.json switches the bar and lock to these plugins
  for d in notch lock; do has "$d" "${PICK[@]}" || { PICK+=("$d"); echo "Adding $d: your bar layout needs it."; }; done
fi

REMOVE=()
for c in "${PREV[@]}"; do has "$c" "${PICK[@]}" || REMOVE+=("$c"); done

say "Plan"
for c in "${ALL[@]}"; do
  if has "$c" "${PICK[@]}"; then
    if has "$c" "${PREV[@]}"; then echo "  update   $c"; else echo "  install  $c"; fi
  elif has "$c" "${REMOVE[@]}"; then echo "  remove   $c"
  fi
done
(( ${#PICK[@]} + ${#REMOVE[@]} )) || { echo "  nothing to do"; exit 0; }
confirm "Go ahead?" || die "cancelled"

# ── Source: this repo, for config files and the uninstaller ──
# Updated in place when possible; a missing, broken or diverged copy is cloned fresh.
if ! { [[ -d $SRC/.git ]] && git -C "$SRC" pull -q --ff-only 2>/dev/null; }; then
  rm -rf "$SRC"
  git clone -q --depth 1 "$GH/omarchy-graphite-glass" "$SRC" || die "couldn't download $GH/omarchy-graphite-glass"
fi
mkdir -p "$STATE_DIR"
touch "$MANIFEST"
printf '%s\n' "${PICK[@]}" >"$WANTED"

FAILED=()
if (( ${#REMOVE[@]} )); then
  say "Removing ${REMOVE[*]}"
  GG_KEEP_STATE=1 bash "$SRC/uninstall.sh" --yes "${REMOVE[@]}" || FAILED+=(removal)
fi

# ── Helpers ───────────────────────────────────────────────────
# A symlink here is a development checkout (the author's machine): never write through it.
dev_link() { [[ -L $1 ]] && { echo "  $1 is a development link, leaving it alone"; return 0; }; return 1; }

sync_file() { # <part> <src> <dst>
  local part=$1 src=$2 dst=$3
  [[ -f $dst ]] && cmp -s "$src" "$dst" && return 0 # already in sync
  if awk -F'\t' -v p="$dst" '$2 == p { found = 1 } END { exit !found }' "$MANIFEST"; then
    [[ -f $dst ]] && cp -p "$dst" "$dst.bak.$STAMP" # changed since the last sync: keep that version
  else
    # First time: save your file before replacing it, then record it. Done in this order,
    # an interrupted run just saves the same original again next time.
    local kind=new
    if [[ -e $dst ]]; then
      kind=orig
      mkdir -p "$ORIG$(dirname "$dst")"
      cp -p "$dst" "$ORIG$dst"
    fi
    printf '%s\t%s\t%s\n' "$part" "$dst" "$kind" >>"$MANIFEST"
  fi
  mkdir -p "$(dirname "$dst")"
  cp --preserve=mode "$src" "$dst.gg-tmp" && mv "$dst.gg-tmp" "$dst"
  echo "  wrote $dst"
}

sync_path() { # <part> <path under dotfiles/> <destination> [regex of files to skip]
  local part=$1 src="$SRC/dotfiles/$2" dst=$3 skip=${4:-} f rel
  dev_link "$dst" && return 0
  [[ -e $src ]] || return 0
  if [[ -f $src ]]; then sync_file "$part" "$src" "$dst"; return 0; fi
  while IFS= read -r -d '' f; do
    rel=${f#"$src"/}
    [[ -n $skip && $rel =~ $skip ]] && continue
    sync_file "$part" "$f" "$dst/$rel"
  done < <(find "$src" -type f -print0)
}

add_or_update_plugin() { # <repo> <plugin id>
  local dir="$PLUGINS/$2"
  if dev_link "$dir"; then return 0; fi
  if [[ -d $dir/.git ]] && omarchy plugin update "$2" --yes; then return 0; fi
  if [[ -e $dir ]]; then
    echo "  $2 couldn't be updated in place, reinstalling it"
    omarchy plugin remove "$2" --yes >/dev/null 2>&1 || rm -rf "$dir"
  fi
  omarchy plugin add "$GH/$1" --yes
}

append_once() { # <file> <text>: adds a marked block unless it's already there
  [[ -f $1 ]] && grep -qF "$MARK" "$1" && return 0
  printf '%s' "$2" >>"$1"
}

# ── Parts ─────────────────────────────────────────────────────
part_hypr() {
  sync_path hypr hypr "$CFG/hypr" '^(monitors\.|README\.md$|\.luarc\.json$)'
}

part_terminals() {
  for t in foot kitty ghostty alacritty btop; do sync_path terminals "$t" "$CFG/$t"; done
  sync_path terminals starship.toml "$CFG/starship.toml"
}

part_shell() {
  sync_path shell omarchy/shell.json "$CFG/omarchy/shell.json"
  sync_path shell omarchy/shell.toml "$CFG/omarchy/shell.toml"
  for d in extensions hooks branding; do sync_path shell "omarchy/$d" "$CFG/omarchy/$d"; done
}

part_theme() {
  local t="$THEMES/graphite-glass"
  dev_link "$t" && return 0
  if [[ -d $t/.git ]] && git -C "$t" pull -q --ff-only 2>/dev/null; then
    echo "  theme updated"
    if [[ $(omarchy theme current 2>/dev/null) == "Graphite Glass" ]]; then omarchy theme set graphite-glass; fi
  else
    [[ -e $t ]] && echo "  theme couldn't be updated in place, reinstalling it"
    omarchy theme install "$GH/omarchy-graphite-glass-theme"
  fi

  # Omarchy drops a cloned theme's hyprland.lua (it can run code), so keep the glass
  # look (rounding, translucency, borders, blur) in your own config instead.
  mkdir -p "$CFG/hypr"
  curl -fsSLo "$CFG/hypr/graphite-glass.lua.gg-tmp" "$RAW/omarchy-graphite-glass-theme/main/hyprland.lua"
  mv "$CFG/hypr/graphite-glass.lua.gg-tmp" "$CFG/hypr/graphite-glass.lua"
  append_once "$HYPR" "$(printf '\n-- Graphite Glass theme: glass look (%s)\nlocal graphite_glass = os.getenv("HOME") .. "/.config/hypr/graphite-glass.lua"\nlocal ff = io.open(graphite_glass); if ff then ff:close(); dofile(graphite_glass) end\n' "$MARK")"$'\n'

  # ...and foot's translucent background, which Omarchy also regenerates without.
  local foot="$CFG/foot/foot.ini"
  if [[ -f $foot ]] && ! grep -q '^alpha=' "$foot"; then
    append_once "$foot" "$(printf '\n# Graphite Glass: translucent background (%s)\n[colors-dark]\nalpha=0.58\n' "$MARK")"$'\n'
  fi
}

part_notch() {
  add_or_update_plugin omarchy-notch-notifications kashif.notifications
  add_or_update_plugin omarchy-notch kashif.notch
  [[ -L $PLUGINS/kashif.notch ]] || bash "$PLUGINS/kashif.notch/install.sh"
}

part_lock() {
  add_or_update_plugin omarchy-glass-lock kashif.lock
  omarchy plugin enable kashif.lock
  omarchy plugin disable omarchy.lock || true
}

# Runs one part in a subshell with errors on, so a failure stops that part only.
run_part() { # <part>
  say "${INFO[$1]%% - *}"
  local rc
  set +e
  (set -e; "part_$1")
  rc=$?
  set -e
  if (( rc )); then echo "  !! $1 failed (exit $rc); the other parts carry on"; FAILED+=("$1"); fi
}

# Config files first: the theme then adds its lines on top of them.
for c in hypr terminals shell theme notch lock; do has "$c" "${PICK[@]}" && run_part "$c"; done

# Remember what is installed: everything picked, except new parts that failed.
INSTALLED=()
for c in "${ALL[@]}"; do
  has "$c" "${PICK[@]}" || continue
  if has "$c" "${FAILED[@]}" && ! has "$c" "${PREV[@]}"; then continue; fi
  INSTALLED+=("$c")
done
# ...plus unticked parts whose removal failed: uninstall.sh still lists them.
STILL=()
[[ -f $COMPONENTS ]] && mapfile -t STILL <"$COMPONENTS"
for c in "${REMOVE[@]}"; do has "$c" "${STILL[@]}" && INSTALLED+=("$c"); done
printf '%s\n' "${INSTALLED[@]}" >"$COMPONENTS"

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true

if (( ${#FAILED[@]} )); then
  say "Finished with problems in: ${FAILED[*]}"
  echo "Run the installer again to retry; finished parts are skipped or just updated."
  exit 1
fi
say "Done: ${INSTALLED[*]}"
echo "Run this again any time to update, add or remove parts."
echo "Remove everything with: bash $SRC/uninstall.sh"
