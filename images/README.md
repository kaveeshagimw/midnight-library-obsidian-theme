# Images

| File | Purpose |
| --- | --- |
| `screenshot.png` | **512x288.** The community directory listing image. Regenerate it with `scripts/screenshot.ps1`. |
| `gallery-reading.png` | Dark: title, properties, prose, H1 and H2, bookmark ribbon. Source of `screenshot.png` (cropped to the note column). |
| `gallery-extracts.png` | Dark: minor headings and two extracts (Live Preview; the deckled edge and folio show in Reading view). |
| `gallery-tables.png` | Dark: lists, checklist, table, code, footnote. |
| `gallery-callouts.png` | Dark: bookplate and reading callouts. |
| `gallery-graph.png` | Dark: graph view in the gilt frame. |
| `gallery-light-reading.png` | Light: title, properties, prose, H1 and H2, bookmark ribbon. |
| `gallery-light-extracts.png` | Light: minor headings and two extracts on cream (Live Preview). |
| `gallery-light-tables.png` | Light: checklist, table, code, footnote, bookplate callouts. |
| `gallery-light-graph.png` | Light: graph view in the gilt frame. |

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

   The committed `screenshot.png` was instead cropped by hand to the note
   column, so the text stays legible at 512x288.
