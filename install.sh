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
# What it remembers lives in ~/.local/state/omarchy-graphite-glass:
#   components   the parts you chose last time
#   files        every config file it wrote (part<TAB>path)
#   originals/   your version of each file it replaced, put back by uninstall.sh
set -euo pipefail

GH="https://github.com/Kashif-Kamran"
RAW="https://raw.githubusercontent.com/Kashif-Kamran"
SRC="$HOME/.local/share/omarchy-graphite-glass"
STATE_DIR="$HOME/.local/state/omarchy-graphite-glass"
COMPONENTS="$STATE_DIR/components" MANIFEST="$STATE_DIR/files" ORIG="$STATE_DIR/originals"
CFG="$HOME/.config"
THEMES="$CFG/omarchy/themes" PLUGINS="$CFG/omarchy/plugins" HYPR="$CFG/hypr/hyprland.lua"
STAMP=$(date +%s)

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
  -h | --help) sed -n '2,16p' "$0"; exit 0 ;;
  *) a=${a#--}; has "$a" "${ALL[@]}" || die "unknown part '$a' (parts: ${ALL[*]})"; PICK+=("$a") ;;
  esac
done

PREV=()
[[ -f $COMPONENTS ]] && mapfile -t PREV <"$COMPONENTS"

if (( ${#PICK[@]} == 0 )); then
  preset=("${PREV[@]}")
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

# ── Source: this repo, for dotfiles and the uninstaller ───────
if [[ -d $SRC/.git ]]; then git -C "$SRC" pull -q --ff-only; else git clone -q --depth 1 "$GH/omarchy-graphite-glass" "$SRC"; fi
mkdir -p "$STATE_DIR"
touch "$MANIFEST"

if (( ${#REMOVE[@]} )); then
  say "Removing ${REMOVE[*]}"
  GG_KEEP_STATE=1 bash "$SRC/uninstall.sh" --yes "${REMOVE[@]}"
fi

# ── Helpers ───────────────────────────────────────────────────
# A symlink here is a development checkout (the author's machine): never write through it.
dev_link() { [[ -L $1 ]] && { echo "$1 is a development link, leaving it alone"; return 0; }; return 1; }

sync_file() { # <part> <src> <dst>
  local part=$1 src=$2 dst=$3
  [[ -f $dst ]] && cmp -s "$src" "$dst" && return 0
  if grep -qF -- $'\t'"$dst" "$MANIFEST"; then
    [[ -f $dst ]] && cp -p "$dst" "$dst.bak.$STAMP" # changed since the last sync: keep it
  else
    printf '%s\t%s\n' "$part" "$dst" >>"$MANIFEST"
    if [[ -e $dst ]]; then mkdir -p "$ORIG$(dirname "$dst")"; cp -p "$dst" "$ORIG$dst"; fi
  fi
  mkdir -p "$(dirname "$dst")"
  cp --preserve=mode "$src" "$dst"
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
  if dev_link "$dir"; then return 0
  elif [[ -d $dir ]]; then omarchy plugin update "$2" --yes
  else omarchy plugin add "$GH/$1" --yes
  fi
}

# Lines added inside your own files start with this marker, so uninstall.sh can find them.
MARK="added by the omarchy-graphite-glass installer"

# ── Parts (dotfiles first: the theme then adds its lines on top) ──
if has hypr "${PICK[@]}"; then
  say "Hyprland setup"
  sync_path hypr hypr "$CFG/hypr" '^(monitors\.|README\.md$|\.luarc\.json$)'
fi

if has terminals "${PICK[@]}"; then
  say "Terminals and prompt"
  for t in foot kitty ghostty alacritty btop; do sync_path terminals "$t" "$CFG/$t"; done
  sync_path terminals starship.toml "$CFG/starship.toml"
fi

if has shell "${PICK[@]}"; then
  say "Omarchy bar layout, menu and hooks"
  sync_path shell omarchy/shell.json "$CFG/omarchy/shell.json"
  sync_path shell omarchy/shell.toml "$CFG/omarchy/shell.toml"
  for d in extensions hooks branding; do sync_path shell "omarchy/$d" "$CFG/omarchy/$d"; done
fi

if has theme "${PICK[@]}"; then
  say "Graphite Glass theme"
  t="$THEMES/graphite-glass"
  if ! dev_link "$t"; then
    if [[ -d $t/.git ]]; then
      git -C "$t" pull -q --ff-only
      [[ $(omarchy theme current 2>/dev/null) == "Graphite Glass" ]] && omarchy theme set graphite-glass
    else
      omarchy theme install "$GH/omarchy-graphite-glass-theme"
    fi

    # Omarchy drops a cloned theme's hyprland.lua (it can run code), so keep the glass
    # look (rounding, translucency, borders, blur) in your own config instead.
    curl -fsSLo "$CFG/hypr/graphite-glass.lua" "$RAW/omarchy-graphite-glass-theme/main/hyprland.lua"
    if ! grep -qF "$MARK" "$HYPR" 2>/dev/null; then
      printf '\n-- Graphite Glass theme: glass look (%s)\nlocal graphite_glass = os.getenv("HOME") .. "/.config/hypr/graphite-glass.lua"\nlocal ff = io.open(graphite_glass); if ff then ff:close(); dofile(graphite_glass) end\n' "$MARK" >>"$HYPR"
    fi

    # ...and foot's translucent background, which Omarchy also regenerates without.
    foot="$CFG/foot/foot.ini"
    if [[ -f $foot ]] && ! grep -q '^alpha=' "$foot"; then
      printf '\n# Graphite Glass: translucent background (%s)\n[colors-dark]\nalpha=0.58\n' "$MARK" >>"$foot"
    fi
  fi
fi

if has notch "${PICK[@]}"; then
  say "Notch bar and notifications"
  add_or_update_plugin omarchy-notch-notifications kashif.notifications
  add_or_update_plugin omarchy-notch kashif.notch
  [[ -L $PLUGINS/kashif.notch ]] || bash "$PLUGINS/kashif.notch/install.sh"
fi

if has lock "${PICK[@]}"; then
  say "Glass lock screen"
  add_or_update_plugin omarchy-glass-lock kashif.lock
  omarchy plugin enable kashif.lock
  omarchy plugin disable omarchy.lock || true
fi

printf '%s\n' "${PICK[@]}" >"$COMPONENTS"
hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true

say "Done: ${PICK[*]}"
echo "Run this again any time to update, add or remove parts."
echo "Remove everything with: bash $SRC/uninstall.sh"
