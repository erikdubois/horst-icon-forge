<h1 align="center">
  <img src="kiro.jpg" alt="Kiro" width="220" />
  <br />
  Horst Icon Forge
</h1>

![Last-Commit](https://img.shields.io/github/last-commit/erikdubois/horst-icon-forge?style=for-the-badge)

---

A small **toolkit for mass-producing folder-icon-theme repos** the way the *Horst* collection
was built: take a source icon theme that ships per-colour folder (`places/`) icons, extract
just those, and stamp out one publishable repo per colour for each inherit base
(`neo-candy-icons`, `Surfn`) — complete with `index.theme`, PKGBUILD recipe, and `flow-*`
wiring.

This repo is a **generator + recipe**, not an installable icon theme. It is **self-contained**:
the master SVG, the alias symlinks, and the scaffold templates all live here, so making a new
theme needs nothing outside this folder (except the `~/EDU` / `~/KIRO-PKG-BUILD-ICONS` targets
it writes into).

## What's here

| Path | Purpose |
|------|---------|
| [`svg/green.svg`](./svg) | Master SVG — every colour is this with one accent hex swapped. + `extra.svg`, the upstream `generate-color-variations.py` (provenance). |
| [`extra-links/`](./extra-links) | The shared folder-name alias symlinks dropped into every size dir. |
| [`templates/`](./templates) | Scaffold files copied into each generated repo: `setup.sh`, `up.sh`, `.gitignore`, `kiro.jpg`, `LICENSE`, `build.sh`. |
| [`render-colour.sh`](./render-colour.sh) | `render-colour.sh <Name> <hex>` → generate + render `build/Mint-Y-<Name>/places/…`. |
| [`extract-places.sh`](./extract-places.sh) | Copy rendered `places/` per colour into `build/staging`, add aliases, strip trash, write each `index.theme`. |
| [`scaffold-theme-repos.sh`](./scaffold-theme-repos.sh) | Turn staging into `~/EDU` repos + `~/KIRO-PKG-BUILD-ICONS` recipes + metas. Skips repos that already have `.git` (safe re-runs). |
| [`NEW-THEME.md`](./NEW-THEME.md) | **The recipe** — full checklist with every gotcha. |

`build/` (generated SVGs, rendered PNGs, staging) is git-ignored.

## Quick start — add one colour

```bash
./render-colour.sh Casablanca fdb95b     # generate + render the variant
./extract-places.sh Casablanca           # -> build/staging (one colour)
./scaffold-theme-repos.sh Casablanca     # create the 2 repos + recipes; metas refreshed
```

No args = process the whole collection. The checked-in config reproduces the **Horst**
collection (15 colours × 2 families: `neo-candy-icons` + `Surfn`). See [`NEW-THEME.md`](./NEW-THEME.md)
for flow wiring, quality gates, and the publish step.

## License

[LICENSE](./LICENSE) — GPL-3.0.
