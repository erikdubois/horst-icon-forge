#!/bin/bash
set -euo pipefail

#####################################################################
# Author : Erik Dubois
# Website : https://kiroproject.be
#
# DO NOT JUST RUN THIS. EXAMINE AND JUDGE. RUN AT YOUR OWN RISK.
#
# Purpose:
#   Scaffold the publishable Horst folder-icon theme repos from the
#   already-extracted staging payload (horst-output/). For each of the
#   14 colours it creates two source repos (neo-candy + Surfn families)
#   under ~/EDU and a matching PKGBUILD recipe under
#   ~/KIRO-PKG-BUILD-ICONS, plus one meta package per family. Mirrors
#   the existing neo-candy-mint-y-* / surfn-mint-y-* repos exactly.
#
# Why:
#   28 repos + 28 recipes + 2 metas is far too much to hand-build
#   consistently. This generates them deterministically from the
#   verified staging output and the canonical model templates. Nothing
#   is pushed - git init / publish is a separate, gated step.
#####################################################################

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# ╔══════════════════════════════════════════════════════════════╗
# ║  CONFIGURE FOR YOUR THEME SET — must match extract-places.sh.  ║
# ║  STAGING = the extractor's OUT_DIR. Defaults = Horst.          ║
# ╚══════════════════════════════════════════════════════════════╝
STAGING="$SCRIPT_DIR/build/staging"           # = extract-places.sh OUT_DIR
EDU="$HOME/EDU"
PKGBASE="$HOME/KIRO-PKG-BUILD-ICONS"

# Self-contained templates (setup.sh, up.sh, .gitignore, kiro.jpg, LICENSE, build.sh).
NEO_MODEL="$SCRIPT_DIR/templates"
SURFN_MODEL="$SCRIPT_DIR/templates"
BUILD_SH="$SCRIPT_DIR/templates/build.sh"   # identical across families

PKGVER="26.06"
PKGREL="01"
DATESTAMP="2026.06.24"

# Capitalised colour suffixes (lowercase form derived per colour).
SUFFIXES=(Green Aqua Blue Dark-Blue Brown Grey Lilac Orange Pink Purple Red Sand Teal Yellow Casablanca)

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

lc() { echo "$1" | tr '[:upper:]' '[:lower:]'; }

# Generate the per-colour PKGBUILD for one family.
write_pkgbuild() {
  local repo="$1" theme="$2" pkgdesc="$3" basepkg="$4" srcvar="$5" dest="$6"
  cat > "$dest/PKGBUILD" <<EOF
# Maintainer: Erik Dubois <erik.dubois@gmail.com>
pkgname=${repo}-icons-git
pkgver=${PKGVER}
pkgrel=${PKGREL}
_destname1="/usr/share/icons/"
pkgdesc="${pkgdesc}"
arch=('any')
url="https://github.com/erikdubois/${repo}"
license=('GPL3')
makedepends=('git')
options=(!strip !emptydirs)
depends=('${basepkg}')
source=('${srcvar}::git+https://github.com/erikdubois/${repo}.git')
sha256sums=('SKIP')

package() {
  install -dm 755 \${pkgdir}\${_destname1}
  cp -r \${srcdir}/${srcvar}/\${_destname1}* \${pkgdir}\${_destname1}
}
EOF
}

# Generate README / CHANGELOG / CLAUDE for one repo.
write_markdown() {
  local repo="$1" theme="$2" disp="$3" collection="$4" baselink="$5" \
        topmeta="$6" groupmeta="$7" basepkg="$8" repodir="$9"

  cat > "$repodir/README.md" <<EOF
<h1 align="center">
  <img src="kiro.jpg" alt="Kiro" width="220" />
  <br />
  ${disp}
</h1>

![Last-Commit](https://img.shields.io/github/last-commit/erikdubois/${repo}?style=for-the-badge)

---

A colour variant of the ${baselink} icon theme. Ships only the **${theme}** folder (places) icons and inherits the base **${collection}** icon set, so \`${basepkg}\` is required. Folder-colour icons are sourced from the Mint-Y icon set.

## Installation (Arch / Kiro — nemesis_repo)

\`\`\`bash
# Everything — the whole ${collection} collection (base + all variants)
sudo pacman -S ${topmeta}

# The ${collection} Horst family (base + all Horst colour variants)
sudo pacman -S ${groupmeta}

# Only this variant
sudo pacman -S ${repo}-icons-git
\`\`\`

\`${basepkg}\` (the base theme) is pulled in automatically as a dependency.

## License

[LICENSE](./LICENSE) — GPL-3.0, following the LinuxMint upstream.
EOF

  cat > "$repodir/CHANGELOG.md" <<EOF
# Changelog

## ${DATESTAMP} — initial Horst colour repo

### What Changed

Initial standalone repo. The **${theme}** folder icons are the places-only set extracted from
the Mint-Y source and re-based onto **${collection}**. Packaged as \`${repo}-icons-git\`,
depending on \`${basepkg}\`.

### Technical Details

- \`places/\` folder icons extracted per colour; \`index.theme\` written for ${disp}.
- Shared folder-name alias symlinks added in every size dir (desktop, downloads, gnome-fs-*, etc.).
- \`icon-theme.cache\` not shipped — rebuilt by the pacman gtk-update-icon-cache hook on install.

### Files Modified

- Initial scaffold + usr/share/icons/${theme}/
EOF

  cat > "$repodir/CLAUDE.md" <<EOF
# CLAUDE.md — ${repo}

## Project overview

Standalone repo for the **${theme}** folder-icon theme — the places-only folder set extracted
from Mint-Y, re-based onto the ${collection} fallback. Part of the Horst collection.

## Current state

Ships one theme: \`usr/share/icons/${theme}/\` — folders only. Packaged as \`${repo}-icons-git\`
(recipe in \`~/KIRO-PKG-BUILD-ICONS/${repo}/\`), \`depends=('${basepkg}')\`.

## Patterns & decisions

- Folders only; everything else inherits ${collection}. \`icon-theme.cache\` gitignored
  (rebuilt by the pacman hook on install). Theme/repo casing follows the family convention.
EOF
}

build_repo() {
  local family="$1" suffix="$2"
  local lower; lower="$(lc "$suffix")"
  local repo theme disp collection baselink topmeta groupmeta basepkg srcvar pkgdesc

  if [ "$family" = "neo" ]; then
    repo="neo-candy-horst-$lower"; theme="$repo"
    disp="Neo Candy Horst-$suffix"; collection="neo-candy-icons"
    baselink="[neo-candy-icons](https://github.com/erikdubois/neo-candy-icons)"
    topmeta="neo-candy-icons-meta"; groupmeta="neo-candy-horst-meta"
    basepkg="neo-candy-icons-git"; srcvar="NeoCandy"
    pkgdesc="Neo Candy Horst-$suffix icon theme (folders)"
  else
    repo="surfn-horst-$lower"; theme="Surfn-Horst-$suffix"
    disp="Surfn Horst-$suffix"; collection="Surfn"
    baselink="[Surfn](https://github.com/erikdubois/surfn)"
    topmeta="surfn-icons-meta"; groupmeta="surfn-horst-meta"
    basepkg="surfn-icons-git"; srcvar="Surfn"
    pkgdesc="Surfn Horst-$suffix icon theme"
  fi

  local model
  [ "$family" = "neo" ] && model="$NEO_MODEL" || model="$SURFN_MODEL"

  # ---- source repo under ~/EDU ----
  local repodir="$EDU/$repo"
  # Never clobber an already-initialised (published) repo — keeps re-runs safe.
  if [ -d "$repodir/.git" ]; then
    log_info "skip existing repo (has .git): $repo"
    return 0
  fi

  local src_theme="$STAGING/$theme"
  if [ ! -d "$src_theme" ]; then
    log_error "missing staging payload: $src_theme (run extract-places.sh first)"
    exit 1
  fi

  log_info "repo  $repo"
  rm -rf "$repodir"
  mkdir -p "$repodir/usr/share/icons"
  cp -a "$src_theme" "$repodir/usr/share/icons/$theme"

  cp -a "$model/setup.sh" "$model/up.sh" "$model/.gitignore" "$model/kiro.jpg" "$model/LICENSE" "$repodir/"
  write_markdown "$repo" "$theme" "$disp" "$collection" "$baselink" \
                 "$topmeta" "$groupmeta" "$basepkg" "$repodir"

  # ---- build recipe under ~/KIRO-PKG-BUILD-ICONS ----
  local pkgdir="$PKGBASE/$repo"
  mkdir -p "$pkgdir"
  write_pkgbuild "$repo" "$theme" "$pkgdesc" "$basepkg" "$srcvar" "$pkgdir"
  cp -a "$BUILD_SH" "$pkgdir/build.sh"
}

write_meta() {
  local family="$1"
  local pkgname basepkg pkgdesc prefix
  if [ "$family" = "neo" ]; then
    pkgname="neo-candy-horst-meta"; basepkg="neo-candy-icons-git"
    pkgdesc="Neo Candy Horst — all colour folder themes"; prefix="neo-candy-horst"
  else
    pkgname="surfn-horst-meta"; basepkg="surfn-icons-git"
    pkgdesc="Surfn Horst — all colour folder themes"; prefix="surfn-horst"
  fi

  local dest="$PKGBASE/$pkgname"
  mkdir -p "$dest"
  log_info "meta  $pkgname"

  {
    echo "# Maintainer: Erik Dubois <erik.dubois@gmail.com>"
    echo "pkgname=${pkgname}"
    echo "pkgver=${PKGVER}"
    echo "pkgrel=${PKGREL}"
    echo "pkgdesc=\"${pkgdesc}\""
    echo "arch=('any')"
    echo "url=\"https://github.com/erikdubois/${pkgname}\""
    echo "license=('GPL3')"
    echo "options=(!strip !emptydirs)"
    echo "depends=("
    echo "  '${basepkg}'"
    local s lower
    for s in "${SUFFIXES[@]}"; do
      lower="$(lc "$s")"
      echo "  '${prefix}-${lower}-icons-git'"
    done
    echo ")"
    echo "source=()"
    echo ""
    echo "package() {"
    echo "  :"
    echo "}"
  } > "$dest/PKGBUILD"

  # Meta still needs the build.sh recipe (version bump + makepkg + repo copy).
  cp -a "$BUILD_SH" "$dest/build.sh"
}

main() {
  log_section "Scaffolding Horst repos (EDU=$EDU, PKG=$PKGBASE)"

  for m in "$STAGING" "$NEO_MODEL" "$SURFN_MODEL" "$BUILD_SH"; do
    [ -e "$m" ] || { log_error "required input missing: $m"; exit 1; }
  done

  # Optional args = suffix values to scaffold (e.g. Casablanca). No args = all.
  # Metas are always regenerated from the full SUFFIXES list.
  local want=("$@") s
  for s in "${SUFFIXES[@]}"; do
    if [ "${#want[@]}" -gt 0 ] && ! printf '%s\n' "${want[@]}" | grep -qxF "$s"; then
      continue
    fi
    build_repo neo   "$s"
    build_repo surfn "$s"
  done

  write_meta neo
  write_meta surfn

  log_section "Done — $(( ${#SUFFIXES[@]} * 2 )) repos + recipes + 2 metas"
  log_success "$(basename "$0") done"
}

main "$@"
