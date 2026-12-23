# Midnight Library

A sophisticated, reading-focused theme for [Obsidian](https://obsidian.md). It has dark espresso surfaces, burgundy and antique gold accents, and elegant serif type that's easy on the eyes after dark. Blockquotes look like passages cut from old books.

Midnight Library is free and always will be. If it has made your vault a nicer place to think, you can [buy me a coffee](https://buymeacoffee.com/kaveeshaonobsidian). It helps me keep this theme working as Obsidian changes, and make the next one.

<a href="https://www.buymeacoffee.com/kaveeshaonobsidian"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" width="217" height="60"></a>

![Midnight Library](./images/gallery-reading.png)

![Midnight Library in light mode](./images/gallery-light-reading.png)

<details>
<summary>More screenshots</summary>

**Headings and extracts**

![Headings and extracts](./images/gallery-extracts.png)

**Lists, a book-style table and code**

![Lists, a book-style table and code](./images/gallery-tables.png)

**Bookplate and reading callouts**

![Bookplate and reading callouts](./images/gallery-callouts.png)

**Graph view: the index of the library**

![Graph view: the index of the library](./images/gallery-graph.png)

**Light mode: headings and extracts**

![Light mode: headings and extracts](./images/gallery-light-extracts.png)

**Light mode: lists, table, code and callouts**

![Light mode: lists, table, code and callouts](./images/gallery-light-tables.png)

**Light mode: graph view**

![Light mode: graph view](./images/gallery-light-graph.png)

</details>

## What it looks like

- **Extracts from old books.** Each blockquote is printed on a scrap of aged paper, with:
  - a deckled lower edge and faint foxing
  - a double rule along its head
  - a first line in small capitals
  - an opening quotation mark hanging in the margin
  - a numbered folio in the corner: *Extract · I*, *Extract · II*

  Prefer them dark? Switch to *ink on espresso*.
- **Editorial type:**
  - The title is large, bold and italic, like a magazine feature.
  - H1 headings are wide display capitals and H2 headings are bold italic.
  - H3 headings are spaced small capitals in gold.
  - Small details are set in mono, like a magazine's folio line.
- **Warm, low-contrast surfaces.** Espresso browns with cream text, lit by a faint lamp glow from one corner.
- **A bookmark ribbon** hangs from the top of each note. The open file in the sidebar is marked the same way.
- **Book details:**
  - Rules are asterisms (⁂).
  - Tables are set like a printed book's, with no vertical lines.
  - Highlights look like a reader's pencil.
  - Callouts are framed like bookplates.
  - Numbers use old-style figures.
- **Reading callouts:** `[!reading]`, `[!finished]`, `[!abandoned]`, `[!review]`, `[!marginalia]`, `[!vocabulary]`, `[!chapter]`.
- **A light mode** shows the same reading room by day.
- **Styled throughout:** file explorer, tabs, command palette, search, graph view, canvas and the empty tab. It covers Dataview, Tasks, Kanban and Calendar, with passes for mobile and print.

## Reading controls

With the [Style Settings](https://github.com/mgmeyers/obsidian-style-settings) plugin you can set:

- **Line width:** narrow (pocket edition), book, or wide (folio). This needs *Readable line length* switched on under Settings → Editor.
- **Line spacing:** from 1.4 to 2.1.
- **Paragraphs:** spaced, or set like a book, with no gap and an indent on every paragraph after the first.
- **Justified text**, with hyphenation.
- **A drop cap** on each note's first paragraph.

Book paragraphs, justification and the drop cap show in Reading view. The editor keeps plain paragraphs so the cursor behaves.

## Extracts

Write a blockquote as usual:

```markdown
> It was a quiet hour, the last lamp burning over the long table…
>
> <cite>Author Name</cite>
```

A `<cite>` line is set right-aligned in italics, as an attribution. In Style Settings you can change the folio label, hide the folio, or print extracts on the dark page instead of aged paper.

## Installing

**From Obsidian:** go to Settings → Appearance → Themes → Manage. Search for *Midnight Library*, then choose Install and use.

**By hand:**

1. Make a folder named `Midnight Library` in your vault's `.obsidian/themes/`.
2. Put `theme.css` and `manifest.json` from the [latest release](../../releases/latest) in that folder.
3. Pick the theme under Settings → Appearance.

## Other settings

Style Settings also lets you:

- switch the accent between burgundy and antique gold
- hide the bookmark ribbon or the candlelight
- change the quotation on the empty tab
- use a sans-serif interface
- change the display, reading, interface and monospace fonts

The theme works without the plugin and uses its defaults.

## Fonts

The theme bundles no fonts and fetches nothing. It uses the first of these that your system has:

- **Display:** **Playfair Display**, Bodoni Moda, Libre Bodoni, Bodoni MT or Didot
- **Reading:** **EB Garamond**, Crimson Pro, Libre Caslon Text, Iowan Old Style or Palatino Linotype
- **Interface:** **Libre Caslon Text**, Iowan Old Style, Palatino Linotype or Georgia
- **Small print and code:** **IBM Plex Mono**, JetBrains Mono, Cascadia Mono or Consolas

All the bold faces are free, and the theme looks best with them installed.

## Licence

[MIT](./LICENSE)
