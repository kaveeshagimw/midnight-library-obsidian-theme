# Working on Midnight Library

Releases are made with `scripts/release.ps1`; see the README for the theme itself.

## Local setup

Link the repo into a vault so edits show up live:

```powershell
.\scripts\install.ps1
```

That creates a directory junction from `YourVault/.obsidian/themes/Midnight Library`
back to this repo, so saving `theme.css` updates Obsidian immediately. Pass
`-Copy` instead if the vault is on another drive.

A new theme only appears in Obsidian's theme list after a restart; `Ctrl+R`
reloads the app. After that, edits to `theme.css` apply on save.

Use `Ctrl+Shift+I` to open developer tools and inspect which variables and
selectors drive an element.

## Station rules

These come from Obsidian's theme guidelines, and the automated review enforces
some of them:

- **No network calls.** Fonts and images must be bundled, embedded as data URLs.
  A theme that fetches anything will be rejected.
- **No `!important`.** It stops users overriding the theme with their own
  snippets.
- **Low-specificity selectors.** Prefer setting a CSS variable over writing a
  deep class selector. Broken selectors are the main maintenance burden as
  Obsidian's internals change.
- **Colours under `.theme-dark` / `.theme-light`; everything else under `body`.**
  Use `:root` sparingly.
- Keep all colours derived from the palette block at the top of `theme.css` so
  the theme can be retuned in one place.

## Before releasing

```powershell
.\scripts\check.ps1
```

This checks the required files, validates `manifest.json`, and looks for remote
assets, `!important` and unbalanced braces. CI runs the same checks.

To rebuild the 512x288 listing image after a visual change:

```powershell
.\scripts\screenshot.ps1
```

Then test by hand:

- [ ] Reading view and editing view agree
- [ ] Callouts of each kind
- [ ] Tables, code blocks, nested lists, checkboxes
- [ ] Command palette and quick switcher
- [ ] Graph view and canvas
- [ ] Search results and in-document find
- [ ] Settings panes
- [ ] Mobile, if you can

## Cutting a release

```powershell
.\scripts\release.ps1 -Version 1.0.1 -Push
```

This bumps `manifest.json`, commits, tags and pushes. The tag must equal the
manifest version exactly — Obsidian looks the release up by that tag — and the
`Release` workflow then builds the release and attaches `theme.css` and
`manifest.json`, which are the two files Obsidian downloads.

Add an entry to `CHANGELOG.md` as part of the same change.

## Publishing to the community directory

First release only; later versions are picked up from new GitHub releases.

1. The repo root needs `theme.css`, `manifest.json`, `README.md`, `LICENSE` and
   a screenshot (512x288 recommended).
2. Publish a GitHub release whose tag matches the manifest version, with
   `theme.css` and `manifest.json` attached.
3. Go to <https://community.obsidian.md>, sign in with an Obsidian account, link
   your GitHub account to prove you own the repo, and use **Add your theme**.

The directory reads `manifest.json` from the default branch's HEAD, so it must
be committed and correct before you submit. If the automated review reports
errors, fix them and publish a new release with a higher version — the theme is
not installable until it passes.

Note that **theme names cannot be changed once submitted**.
