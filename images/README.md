# Images

| File | Purpose |
| --- | --- |
| `screenshot.png` | **512x288.** The community directory listing image. Regenerate it with `scripts/screenshot.ps1`. |
| `gallery-reading.png` | Dark: title, headings and an extract. Source of `screenshot.png`. |

Raw captures (`Screenshot *.png`) are git-ignored; only renamed copies are
committed.

## Taking them

1. Copy `docs/showcase.md` into a vault and open it in Obsidian with this theme.
2. Switch to Reading view with `Ctrl+E`; extracts show their folio there.
3. Capture the window with `Win+Shift+S` and save the capture in this folder.
4. Rebuild the listing image:

   ```powershell
   .\scripts\screenshot.ps1 -Source images/gallery-reading.png -Top 50
   ```
