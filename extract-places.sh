#!/bin/bash
set -euo pipefail

#####################################################################
# Author : Erik Dubois
# Website : https://kiroproject.be
#
# DO NOT JUST RUN THIS. EXAMINE AND JUDGE. RUN AT YOUR OWN RISK.
#
# Purpose:
#   Build the "places-only" Horst icon themes from the Mint-Y source in
#   usr/share/icons. For every selected Mint-Y colour variant it copies
#   just the places/ (folder) icons, drops in the shared alias symlinks
#   from "Extra links needed for our 20+ desktops", and writes a matching
#   index.theme. Each colour is emitted as TWO themes, one per base:
#     - neo-candy-horst-<color>   inherits neo-candy-icons
#     - Surfn-Horst-<Color>       inherits Surfn
#
# Why:
#   The folder icons are the only part that changes per colour. Extracting
#   them into small standalone themes lets each colour ship on its own and
#   inherit everything else from a base theme, instead of duplicating the
#   whole Mint-Y set per colour. Only neo-candy-icons and Surfn are valid
#   inherit bases here - Mint-Y itself is not installed.
#####################################################################

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# ╔══════════════════════════════════════════════════════════════╗
# ║  CONFIGURE FOR YOUR THEME SET — edit everything in this block. ║
# ║  Defaults reproduce the Horst collection from mint-y-icons.    ║
# ╚══════════════════════════════════════════════════════════════╝
SRC_ICONS="$SCRIPT_DIR/build"                 # rendered Mint-Y-<Colour> variants (render-colour.sh)
EXTRA_LINKS="$SCRIPT_DIR/extra-links"         # vendored alias symlinks
OUT_DIR="$SCRIPT_DIR/build/staging"           # staging output (consumed by scaffold)

# The two - and only two - valid inherit bases (both installed in /usr/share/icons).
NEO_INHERITS="neo-candy-icons,hicolor"
SURFN_INHERITS="Surfn,Adwaita,gnome,hicolor"

# Pixel sizes to carry over (each also gets its @2x companion when present).
SIZES=(16 22 24 32 48 64 96 128)

# source variant  ->  Horst colour suffix (capitalised)
declare -A SUFFIX=(
  [Mint-Y]="Green"
  [Mint-Y-Aqua]="Aqua"
  [Mint-Y-Arc]="Blue"
  [Mint-Y-Blue]="Dark-Blue"
  [Mint-Y-Brown]="Brown"
  [Mint-Y-Grey]="Grey"
  [Mint-Y-Orange]="Orange"
  [Mint-Y-Pink]="Pink"
  [Mint-Y-Purple]="Purple"
  [Mint-Y-Red]="Red"
  [Mint-Y-Sand]="Sand"
  [Mint-Y-Spring-Rain]="Lilac"
  [Mint-Y-Teal]="Teal"
  [Mint-Y-Yellow]="Yellow"
  [Mint-Y-Casablanca]="Casablanca"
)

# ── Colours ──────────────────────────────────────────────────────
if [ -t 1 ]; then
  RED="$(tput setaf 1)"; GREEN="$(tput setaf 2)"; YELLOW="$(tput setaf 3)"
  BLUE="$(tput setaf 4)"; CYAN="$(tput setaf 6)"; RESET="$(tput sgr0)"
else
  RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""; RESET=""
fi

# ── Logging ──────────────────────────────────────────────────────
log_section() { echo "${GREEN}############################################################${RESET}"; echo "${GREEN}# $* ${RESET}"; echo "${GREEN}############################################################${RESET}"; }
log_info()    { echo "${BLUE}############ $* ${RESET}"; }
log_warn()    { echo "${YELLOW}############ $* ${RESET}"; }
log_error()   { echo "${RED}############ $* ${RESET}"; }
log_success() { echo "${GREEN}############ $* ${RESET}"; }

# ── Error handling ───────────────────────────────────────────────
on_error() {
  echo "${RED}ERROR on line $1: $2${RESET}"
  sleep 10
}
trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

# ── Functions ────────────────────────────────────────────────────

# Copy the real place icons (and any in-variant symlinks) for one size.
copy_size() {
  local src_size="$1" dst_size="$2"
  mkdir -p "$dst_size"
  cp -a "$src_size/." "$dst_size/"
}

# Add the shared alias symlinks, never clobbering a real icon already present.
add_extra_links() {
  local dst_size="$1" link
  for link in "$EXTRA_LINKS"/*; do
    [ -L "$link" ] || continue          # skip README and any real files
    cp -a -n "$link" "$dst_size/"
  done
}

# Emit the index.theme describing exactly the size dirs we created.
write_index_theme() {
  local theme_dir="$1" theme_name="$2" inherits="$3"
  shift 3
  local dirs=("$@") d
  local list
  list="$(IFS=,; echo "${dirs[*]}")"

  {
    echo "[Icon Theme]"
    echo "Name=$theme_name"
    echo "Inherits=$inherits"
    echo "Comment=Folder (places) icons extracted from Mint-Y - part of the Horst collection."
    echo ""
    echo "Directories=$list"
    echo ""
    for d in "${dirs[@]}"; do
      echo "[$d]"
      echo "Size=${d#places/}" | sed 's/@2x//'
      echo "Context=Places"
      echo "Type=Fixed"
      case "$d" in *@2x) echo "Scale=2";; esac
      echo ""
    done
  } > "$theme_dir/index.theme"
}

# Build one theme: $1 source variant, $2 dir name, $3 display name, $4 inherits.
build_theme() {
  local variant="$1" dir_name="$2" disp_name="$3" inherits="$4"
  local src_places="$SRC_ICONS/$variant/places"
  local theme_dir="$OUT_DIR/$dir_name"
  local places_dir="$theme_dir/places"

  log_info "$variant -> $dir_name"
  rm -rf "$theme_dir"
  mkdir -p "$places_dir"

  local made_dirs=() s sub
  for s in "${SIZES[@]}"; do
    for sub in "$s" "$s@2x"; do
      if [ -d "$src_places/$sub" ]; then
        copy_size "$src_places/$sub" "$places_dir/$sub"
        # Folder-only theme: trash is not a folder and the inherited base
        # supplies it. Only base Mint-Y ships it, so strip for consistency.
        rm -f "$places_dir/$sub"/user-trash.png "$places_dir/$sub"/user-trash-full.png
        add_extra_links "$places_dir/$sub"
        made_dirs+=("places/$sub")
      fi
    done
  done

  write_index_theme "$theme_dir" "$disp_name" "$inherits" "${made_dirs[@]}"

  local n
  n=$(find "$places_dir/48" -maxdepth 1 \( -type f -o -type l \) 2>/dev/null | wc -l)
  log_success "$dir_name ready (${#made_dirs[@]} size dirs, $n entries at 48px)"
}

# Build both family themes (neo-candy + Surfn) for one source variant.
build_variant() {
  local variant="$1" suffix="$2"
  local src_places="$SRC_ICONS/$variant/places"
  if [ ! -d "$src_places" ]; then
    log_warn "skipping $variant - no places/ dir"
    return 0
  fi

  local lower
  lower="$(echo "$suffix" | tr '[:upper:]' '[:lower:]')"

  build_theme "$variant" "neo-candy-horst-$lower" "Neo Candy Horst-$suffix" "$NEO_INHERITS"
  build_theme "$variant" "Surfn-Horst-$suffix"    "Surfn Horst-$suffix"     "$SURFN_INHERITS"
}

main() {
  log_section "Building Horst places themes into $OUT_DIR"

  if [ ! -d "$EXTRA_LINKS" ]; then
    log_error "Extra-links folder not found: $EXTRA_LINKS"
    exit 1
  fi

  mkdir -p "$OUT_DIR"

  # Optional args = suffix values to build (e.g. Casablanca). No args = all.
  local want=("$@") variant suffix
  for variant in $(printf '%s\n' "${!SUFFIX[@]}" | sort); do
    suffix="${SUFFIX[$variant]}"
    if [ "${#want[@]}" -gt 0 ] && ! printf '%s\n' "${want[@]}" | grep -qxF "$suffix"; then
      continue
    fi
    build_variant "$variant" "$suffix"
  done

  log_section "Generated $(( ${#SUFFIX[@]} * 2 )) themes - checking for broken links"
  if find -L "$OUT_DIR" -type l -print | grep -q .; then
    log_warn "Broken symlinks found:"
    find -L "$OUT_DIR" -type l -print
  else
    log_success "No broken symlinks"
  fi

  log_success "$(basename "$0") done"
}

main "$@"
