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

This repo is a **generator + recipe**, not an installable icon theme.

## What's here

| File | Purpose |
|------|---------|
| [`extract-places.sh`](./extract-places.sh) | Copy `places/` icons per colour from a source theme into a staging tree, add the shared alias symlinks, write each `index.theme`. |
| [`scaffold-theme-repos.sh`](./scaffold-theme-repos.sh) | Turn the staging tree into full `~/EDU` source repos + `~/KIRO-PKG-BUILD-ICONS` recipes + meta packages. |
| [`NEW-THEME.md`](./NEW-THEME.md) | **The recipe** — step-by-step checklist for creating a new theme set, with every gotcha. |

## Quick start (new theme set)

1. Read [`NEW-THEME.md`](./NEW-THEME.md) end to end.
2. Edit the `CONFIG` block at the top of `extract-places.sh` (source dir, colour→suffix map,
   inherit bases) and run it → staging output.
3. Edit the `CONFIG` block of `scaffold-theme-repos.sh` and run it → repos + recipes + metas.
4. Wire flows, run the quality gates, `git init`/commit, then publish (see the recipe).

The currently-checked-in config produces the **Horst** collection (14 colours × 2 families)
from `linuxmint/mint-y-icons`, kept as the working reference.

## License

[LICENSE](./LICENSE) — GPL-3.0.
