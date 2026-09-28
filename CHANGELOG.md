# Changelog

## 2026.09.28

### What Changed
- Added `ruff.toml` pinning ruff to the classic rule set. ruff 0.16 widened its implicit rules, so the
  global pre-commit hook started rejecting commits over untouched code (BLE001, PLW1510, I001, ...).

### Technical Details
- Same file as archlinux-tweak-tool: `line-length = 120`, `select = ["E4", "E7", "E9", "F"]`, `E402`
  ignored for `gi.require_version()`. `ruff check .` passes with no code changes.

### Files Modified
- `ruff.toml` (new)

## 2026.06.24 — initial repo

### What Changed

Created **horst-icon-forge**, a toolkit for mass-producing folder-icon-theme collections (the
process that built the Horst set: 14 colours × neo-candy + Surfn). Captures the generator
scripts and the full recipe so the next collection is a short, repeatable job.

### Technical Details

- `extract-places.sh` / `scaffold-theme-repos.sh` — the two proven generators, carried in with
  their `CONFIG` blocks set to the Horst/Mint-Y reference. Edit the config to retarget.
- `NEW-THEME.md` — step-by-step recipe with the convention cheat-sheet and every gotcha hit
  while building Horst (inherit-base rule, per-family casing/license, @2x real dirs, trash
  strip, `.svg`→png alias fix, meta needs build.sh, manual flow `-all`/dispatcher wiring,
  publish gate).
- Standard scaffold copied from a model EDU repo (setup.sh, up.sh, .gitignore, kiro.jpg, LICENSE).

### Files Modified

- Initial scaffold: README.md, NEW-THEME.md, CLAUDE.md, CHANGELOG.md, extract-places.sh,
  scaffold-theme-repos.sh, setup.sh, up.sh, .gitignore, kiro.jpg, LICENSE
