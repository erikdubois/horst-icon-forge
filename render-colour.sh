#!/bin/bash
set -euo pipefail

#####################################################################
# Author : Erik Dubois
# Website : https://kiroproject.be
#
# DO NOT JUST RUN THIS. EXAMINE AND JUDGE. RUN AT YOUR OWN RISK.
#
# Purpose:
#   Generate one folder-colour variant from the vendored master
#   svg/green.svg and render it to PNGs, fully inside this repo.
#     render-colour.sh <Name> <hex>
#   e.g.  render-colour.sh Casablanca fdb95b
#   Produces build/Mint-Y-<Name>/places/<size>[@2x]/*.png, the input
#   the extractor then consumes.
#
# Why:
#   New colours are just the green master with one accent hex swapped
#   (the same mechanism upstream uses). This makes "add a colour" a
#   one-line command and keeps all inputs in this folder.
#####################################################################

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Master accent in svg/green.svg (the green folder fill that gets swapped).
GREEN_ACCENT="8bb158"
MASTER="$SCRIPT_DIR/svg/green.svg"
SIZES=(16 22 24 32 48 64 96 128)

# ── Colours ──────────────────────────────────────────────────────
if [ -t 1 ]; then
  RED="$(tput setaf 1)"; GREEN="$(tput setaf 2)"; BLUE="$(tput setaf 4)"; RESET="$(tput sgr0)"
else
  RED=""; GREEN=""; BLUE=""; RESET=""
fi
log_info()    { echo "${BLUE}############ $* ${RESET}"; }
log_error()   { echo "${RED}############ $* ${RESET}"; }
log_success() { echo "${GREEN}############ $* ${RESET}"; }

on_error() { echo "${RED}ERROR on line $1: $2${RESET}"; sleep 10; }
trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

main() {
  local name="${1:-}" hex="${2:-}"
  if [ -z "$name" ] || [ -z "$hex" ]; then
    log_error "Usage: $(basename "$0") <Name> <hex>   e.g. $(basename "$0") Casablanca fdb95b"
    exit 1
  fi
  hex="${hex#\#}"; hex="${hex:0:6}"          # strip leading # and any alpha
  command -v inkscape >/dev/null || { log_error "inkscape not found"; exit 1; }
  [ -f "$MASTER" ] || { log_error "missing master: $MASTER"; exit 1; }

  local lower; lower="$(echo "$name" | tr '[:upper:]' '[:lower:]')"
  local svg="$SCRIPT_DIR/build/svg/${lower}.svg"
  local out="$SCRIPT_DIR/build/Mint-Y-${name}/places"
  mkdir -p "$(dirname "$svg")"
  rm -rf "$SCRIPT_DIR/build/Mint-Y-${name}"

  log_info "generate $svg  (accent ${GREEN_ACCENT} -> ${hex})"
  sed "s/${GREEN_ACCENT}/${hex}/g" "$MASTER" > "$svg"

  local n=0 size ids id icon
  for size in "${SIZES[@]}"; do
    mkdir -p "$out/$size" "$out/$size@2x"
    ids="$(inkscape -S "$svg" 2>/dev/null | grep -E "_${size}(,|$)" | sed 's/,.*$//' || true)"
    while IFS= read -r id; do
      [ -n "$id" ] || continue
      icon="${id%_${size}}"
      inkscape --export-id="$id" --export-id-only \
               --export-filename="$out/$size/$icon.png" "$svg" >/dev/null 2>&1
      inkscape --export-id="$id" --export-id-only --export-dpi=192 \
               --export-filename="$out/$size@2x/$icon.png" "$svg" >/dev/null 2>&1
      n=$((n+1))
    done <<< "$ids"
  done

  log_success "rendered $n icons (x1+x2) -> $out"
}

main "$@"
