# NEW-THEME.md — recipe for forging a new folder-icon theme set

This is the executable checklist for producing a new colour-theme collection (like Horst)
from a source theme that ships per-colour `places/` folder icons. Follow it in order. The two
scripts do the heavy lifting; the gotchas below are why each step matters.

---

## 0 — Decide the inputs

- **Source theme** — a tree of `Mint-Y-<Colour>/places/<size>/*.png` style variants
  (e.g. `linuxmint/mint-y-icons`). Each colour variant differs only in the folder fill colour.
- **Collection name** — e.g. `Horst`. Used as the suffix prefix for theme dirs/packages.
- **Colour set + renames** — which source variants ship, and under what name. Inspect the
  actual fill colour before trusting a variant name (e.g. Mint-Y "Spring-Rain" renders lilac
  `#ad93ba`, not green):
  ```bash
  grep -oiE '#[0-9a-f]{6}' src/places/<variant>.svg | sort | uniq -c | sort -rn | head
  ```
- **Skip the redundant** — dark variants usually have folder icons **identical** to their light
  twin (verify with `diff -rq`), so ship light only. Skip reduced/novelty variants you don't want.

## 1 — Inherit bases (HARD RULE)

A folder-only theme inherits everything non-folder from a base. **Only inherit from bases that
are actually installed.** In this ecosystem that means exactly two:

| Family | repo dir | theme dir | `Name=` | `Inherits=` |
|--------|----------|-----------|---------|-------------|
| neo-candy | `neo-candy-<col>` (lowercase) | same (lowercase) | `Neo Candy <Disp>` | `neo-candy-icons,hicolor` |
| Surfn | `surfn-<col>` (lowercase) | `Surfn-<Suffix>` (PascalCase) | `Surfn <Disp>` | `Surfn,Adwaita,gnome,hicolor` |

Never inherit from a theme that isn't installed (e.g. `Mint-Y` is **not** installed — inheriting
it breaks every non-folder icon). Both families use `license=('GPL3')` (the CC license is only on
the top-level `surfn-icons-meta`, not per-colour repos).

## 1.5 — Generate & render a colour (`render-colour.sh`)

If the colour **already exists** as a rendered source variant, skip to step 2. To create a
**brand-new** colour (like Casablanca), generate it from the vendored master and render it —
all inside this repo:

```bash
./render-colour.sh Casablanca fdb95b      # <Name> <hex>  -> build/Mint-Y-Casablanca/places/…
```

It swaps the green master accent (`8bb158` in `svg/green.svg`) for your hex and renders every
size (+@2x) with Inkscape. Notes:
- Inkscape 1.x syntax (`--export-filename`); `optipng` is optional and skipped if absent.
- Add the colour to the extractor's `SUFFIX` map (`[Mint-Y-<Name>]="<Suffix>"`) and to the
  scaffolder's `SUFFIXES` so it joins the metas.
- Pick the hex deliberately — verify it renders the colour you mean.

## 2 — Extract (`extract-places.sh [Suffix...]`)

Edit the `CONFIG` block (source dir, extra-links dir, output dir, `SUFFIXES`, colour renames),
then run. It, per colour × family, per size dir (16…128 + @2x):

1. Copies the real `places/` PNGs (and in-variant symlinks) from the source variant.
2. Adds the shared **alias symlinks** (`desktop`, `folder-download` aliases, `gnome-fs-*`,
   `inode-directory`, `gtk-directory`, `org.xfce.thunar`, …) — **no-clobber**, so real icons win.
3. Writes `index.theme` per family.

Gotchas baked in:
- **`@2x` stay real dirs** for these derived folder themes (don't symlink-collapse them —
  that convention is only for the base Surfn theme).
- **Strip `user-trash*`** — trash isn't a folder; the base supplies it. Only the base variant
  ships it, so it's removed for a uniformly folder-only set.
- **A `.svg`-named symlink pointing at a `.png` won't render** — fix such aliases at the source
  (`gtk-open.svg` → `gtk-open.png`) before extracting.
- Reduced variants (fewer real icons) still come out complete because the aliases fill the gaps
  — verify the link targets exist (the alias `folder-open.png → folder-drag-accept.png` even
  supplies a missing `folder-open`).

## 3 — Scaffold (`scaffold-theme-repos.sh [Suffix...]`)

Edit its `CONFIG` block (must match the extractor: collection name, `SUFFIXES`, model repos),
then run. Per colour × family it creates:

- **Source repo** under `~/EDU/<repo>/`: `usr/share/icons/<theme>/` payload + `setup.sh`,
  `up.sh`, `.gitignore`, `kiro.jpg`, `LICENSE` (copied from a model repo) + generated
  `README.md` / `CHANGELOG.md` / `CLAUDE.md`.
- **Build recipe** under `~/KIRO-PKG-BUILD-ICONS/<repo>/`: generated `PKGBUILD`
  (`pkgver=YY.MM`, `pkgrel=01`, `source=git+…`, `sha256sums=SKIP`, `package()` copies `usr/`)
  + `build.sh` **copied verbatim** from a model recipe.
- **Meta package** per family under `~/KIRO-PKG-BUILD-ICONS/<collection>-<family>-meta/`:
  PKGBUILD-only (`source=()`, `depends=` base + all colours) **plus `build.sh`** — the meta still
  needs build.sh, the flow runs it. (Metas have **no** EDU/GitHub source repo.)

## 4 — Quality gates (before commit)

```bash
bash -n extract-places.sh scaffold-theme-repos.sh
for p in ~/KIRO-PKG-BUILD-ICONS/<collection>-*/PKGBUILD; do bash -n "$p"; done
for r in ~/EDU/<collection>-* ; do bash ~/EDU/neo-candy-icons/check-icons.sh "$r"; done   # must be "all themes clean"
grep -rIn "/home/erik\|$(hostname)" ~/EDU/<collection>-*                                  # privacy: must be empty
codespell ~/EDU/<collection>-*/*.md
```

`check-icons.sh` is the canonical validator (broken in-theme symlinks, names with spaces,
committed `icon-theme.cache`, gtk build). Cross-theme symlinks that escape a theme are
legitimate — never "fix" them by deletion.

## 5 — Flow wiring (`~/.bin`)

1. Append per-colour + per-meta lines to `~/.bin/flow-generator/flows.manifest`:
   `flow-<repo>|/home/erik/EDU/<repo>|/home/erik/KIRO-PKG-BUILD-ICONS/<repo>|/home/erik/EDU/nemesis_repo|push_nemesis_repo`
2. **MANUAL** — teach the hand-maintained dispatchers a new group (they are NOT manifest-driven):
   - `~/.bin/flow-neo-candy-family`: add `<collection>` to `resolve_group` + `collect_packages`
     and exclude `neo-candy-<collection>-*` from the `singles` branch.
   - `~/.bin/flow-surfn-family`: add `<collection>` to `resolve_family`.
   - Create thin wrappers `flow-neo-candy-<collection>-all` and `flow-surfn-<collection>-all`
     that `exec` the dispatcher with the group.
3. `~/.bin/flow-generator/generate-flows.sh --dry-run` then for real; verify `flow-*` exist and
   pass `bash -n`.

## 6 — Git + publish (PUBLISH GATE)

```bash
# per repo, local identity only:
git -C "$r" init -b main
git -C "$r" config user.name "Erik Dubois"; git -C "$r" config user.email "erik.dubois@gmail.com"
git -C "$r" remote add origin "git@github.com:erikdubois/$(basename "$r")"
git -C "$r" add <explicit files>            # never git add -A
git -C "$r" commit -m "Initial <collection> colour repo"   # end with Co-Authored-By trailer
```

Do **not** run the repo's `setup.sh` blindly — it does a `sudo` system-editor change.
Creating the public repos + first push is a publish-gate action — only with an explicit go:

```bash
gh repo create "erikdubois/<repo>" --public --description "<Name> — places-only folder icon theme"
git -C "$r" push -u origin main
```

Metas get **no** GitHub repo.

## 7 — Build & publish packages (Erik runs, not Claude)

```bash
flow-<collection>-all                 # surfn wrapper: colours + meta
flow-neo-candy-<collection>-all       # neo-candy colours
flow-neo-candy-family metas           # neo-candy meta (built last)
```

---

### Convention cheat-sheet (the bugs we already hit, so you don't)

- Inherit only `neo-candy-icons` / `Surfn`; both families `GPL3`.
- `@2x` = real dirs here. Strip `user-trash*`. Fix `*.svg`→png alias mismatches at source.
- Meta dirs need `build.sh` too (not just PKGBUILD), and have no source repo.
- Flow `-all` wrappers + the `<collection>` group in the family dispatchers are **manual**.
- Run `check-icons.sh`, privacy grep, and a dry-run `package()` before publishing.
- The scaffolder **skips any repo that already has `.git`** — re-runs never clobber a published
  repo. To regenerate one from scratch, delete its dir first. Metas always rebuild from the
  full `SUFFIXES` list, so adding one colour and re-running keeps the metas correct.
- Pass colour suffixes as args to `extract-places.sh` / `scaffold-theme-repos.sh` to act on a
  subset; no args = the whole collection.
