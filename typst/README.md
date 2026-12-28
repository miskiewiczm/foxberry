# Foxberry for Typst

Slides and documents for [Typst](https://typst.app) in the Foxberry palette: a slide theme built on [Touying](https://touying-typ.github.io) 0.8, a template for lecture notes and lab instructions, math environments shared by both, and a Pandoc route from Quarto.

![Slides from example.typ: title, section, headings and callouts, cards and a table, math environments, figures side by side](../docs/img/typst.png)

| File                | What it is                                                          |
|---------------------|---------------------------------------------------------------------|
| `foxberry.typ`      | the theme                                                           |
| `core.typ`          | the palette and the building blocks, shared by slides and documents |
| `doc.typ`           | the document template: lecture notes and lab instructions           |
| `vendor/shadowed/`  | [shadowed](https://github.com/T1mVo/shadowed) 0.4.0, the blurred window shadows of desk |
| `Foxberry.tmTheme`  | code highlighting, the same file as `themes/bat/Foxberry.tmTheme`   |
| `Nightberry.tmTheme` | code highlighting on Nightberry (dark) slides, in dark Nord colors |
| `example.typ`       | an example deck that uses every building block                      |
| `example-notes.typ` | example lecture notes                                               |
| `example-lab.typ`   | example lab instructions, the sheet and the key from one source     |
| `typst.toml`        | package manifest, for installing the theme as `@local/foxberry`     |
| `quarto/`           | Pandoc filters and templates (decks, documents), a Quarto extension |
| `FOXBERRY-TYPST.md` | rules for agents (and people) writing decks with the theme (Polish) |

## Fonts

Fonts are not distributed with Foxberry. Install these (the Google Fonts releases, `.ttf`; with Homebrew: `font-fira-sans-condensed`, `font-fira-sans`, `font-iosevka-ss04`; Fira Math from its GitHub releases):

- Fira Sans Condensed: Regular, Italic, SemiBold, SemiBoldItalic (slide text)
- Fira Sans: Regular, Italic, SemiBold, SemiBoldItalic, Bold (document text)
- [Fira Math](https://github.com/firamath/firamath) Regular
- [Iosevka](https://github.com/be5invis/Iosevka) SS04 (code)

Do not install Fira Sans **Extra** Condensed next to them: its italic files report the same width as Condensed, and Typst then sets italics in Extra Condensed. Old Homebrew installs of `font-fira-sans` (version 4.202) also carry a second, `.otf` copy of Fira Sans Condensed; `brew reinstall --cask font-fira-sans` replaces it. `pdffonts deck.pdf` shows which files were used.

If you cannot change the installed fonts, put one symlink per file listed above in a folder and compile with `--ignore-system-fonts --font-path that-folder`.

## Use

Copy `foxberry.typ`, `core.typ`, `doc.typ`, `Foxberry.tmTheme` and the `vendor/` folder next to the deck, or install the folder [as a local package](#as-a-local-package):

```typst
#import "foxberry.typ": *
#show: foxberry.with(config-info(
  title: [Lattices and LWE],
  subtitle: [Post-quantum cryptography],
  author: [Author],
))

#title-slide()

= 1. Lattices          // section slide; the text below it is its lead paragraph

== What is a lattice?  // slide title

#definition(title: [lattice])[ … ]
```

```sh
typst watch --root . lecture.typ
```

`--root` must include the folder with `foxberry.typ` when the deck sits in a subfolder and imports `../foxberry.typ`.

Options of `foxberry.with(…)`:

- `lang: "pl"` (default) or `"en"`: names of the math environments and the Polish non-breaking space after one-letter words;
- `aspect: "16-9"` (default) or `"16-10"`: the height stays 600 pt and only the width changes, so text sizes are the same in both;
- `style: "quiet"` (default), `"vivid"` or `"desk"`: see [Styles](#styles);
- `shadow: "soft"` (default) or `"layers"`: the window shadows of desk. `soft` is a real blur from the vendored [shadowed](https://github.com/T1mVo/shadowed) package (an image in the PDF); `layers` are three transparent steps drawn by Typst itself, the fallback if a Typst update breaks the blur. Documents always use the layers, as their windows must break across pages.

## Styles

![The example deck in the vivid style: title slide with the palette stripe, a section slide, callouts with icons, identity-colored cards and numbers, colored math environments](../docs/img/typst-vivid.png)

`quiet` is the lecture style: color only for meaning, typography for structure. `vivid` is for popular talks: tinted boxes with rounded corners, icons in callout titles, blue `===` headings and list markers, a foxberry section slide, a palette stripe on the title slide, a color for each kind of math environment, and identity colors for variants in `cards`. ![The example deck in the desk style: title and section slides with window dots, slide titles in a title bar, callouts, cards, numbers and a table as windows with soft shadows, math environment names colored by kind](../docs/img/typst-desk.png)

`desk` brings the Foxberry desktop to the slides, as in the [showcase](../docs/img/showcase.png): surfaces instead of lines. Every box is a window: lighter paper, a thin frame, rounded corners and a soft shadow. The slide title sits in a gray title bar that shades the slide below it, and the status bar is a strip of paper with the section in frost, as the directory in the prompt, and the page number in bold blue. Callouts get a tinted title bar that shades their body (without a title, only the glyph marks the role), cards a pill (badges share its 60% tint), code blocks line numbers and a language tab, tables a gray header row that shades the first row. As everything around it is pale, the text is a step lighter than ink (Nord 2), inline code has no background, and `####` is a small label in tracked capitals, as in an editor's side panel. The title slide puts the author in a gray pill in the bottom right corner; the title and section slides carry the three window dots in foxberry, the one brand accent. The names of math environments are colored by kind: definition frost, theorem blue, example green, remark foxberry. Display equations stay bare.

All three styles share the functions, text sizes and spacing, so switching a deck from one to another moves almost nothing. Two exceptions in desk can rewrap a line: inline code is 4% larger, to match the x-height of Fira Sans Condensed, and `####` is smaller.

```sh
typst compile example.typ                                       # quiet
typst compile --input style=vivid example.typ example-vivid.pdf   # vivid
typst compile --input style=desk example.typ example-desk.pdf     # desk
```

The vivid and desk styles exist only in Typst; the Reveal theme follows the quiet style.

### Nightberry: dark slides

The quiet style also comes in Nightberry, the dark palette of Foxberry, for recordings, online lectures and dark rooms:

```sh
typst compile --input palette=nightberry example.typ example-nightberry.pdf
```

Nightberry is the dark Nord of the terminal themes. The slide is `#2E3440` and boxes are a step lighter. The original Nord pastels serve as both text and bars, since on a dark slide they need no darkening; only red text is lifted to `#D57780`, as Nord's `#BF616A` has 3:1. Badges are those pastels with dark text, as the mode labels of the dark lualine. Brightness carries the hierarchy: the text is the dimmed terminal text `#BFC5D2`, `####` a step brighter, and titles and bold the brightest `#ECEFF4`. The title of the title and section slides is in that white too, so foxberry stays in the rule under it and in the page number. Code is highlighted with `Nightberry.tmTheme`.

The palette is chosen when the file is compiled, as Typst gives a document no way to set it: the whole deck is Foxberry or Nightberry, and the slides themselves do not change. Nightberry works with the quiet style only; vivid, desk and documents stop with an error. Foxberry is not affected.

### As a local package

```sh
# run in this folder (typst/); macOS:
mkdir -p ~/Library/Application\ Support/typst/packages/local/foxberry
ln -s "$PWD" ~/Library/Application\ Support/typst/packages/local/foxberry/0.1.0
```
On Linux the folder is `~/.local/share/typst/packages/local/foxberry`. Then `#import "@local/foxberry:0.1.0": *` works from any folder.

## Documents

![Documents in the quiet and desk styles: lecture notes with a table of contents, math environments and a callout; lab instructions with tasks and solutions](../docs/img/typst-doc.png)

`foxberry-doc` sets up an A4 document with the building blocks of the slides, for lecture notes, lab instructions and handouts. The same import gives both, so a fragment of a lecture moves into the notes unchanged.

```typst
#import "foxberry.typ": *
#show: foxberry-doc.with(
  title: [Hash functions],
  subtitle: [Notes to lecture 4],
  author: [Author],
  date: [December 2026],
  course: [Cybersecurity and cryptography],
  toc: true,
)

= What a hash function is   // chapter, numbered 1
== Requirements             // section, numbered 1.1
```

Options of `foxberry-doc.with(…)`, all optional:

- `title`, `subtitle`, `author`, `date`, `course`: the title block at the top of the first page;
- `lang: "pl"` (default) or `"en"`;
- `style: "quiet"` (default), a white page for print, or `"desk"`, for the screen: the desk of the slides with off-white windows;
- `toc: true`: a table of contents under the title block;
- `chapter-break: true`: each `=` starts a new page;
- `solutions: true`: see `answer` below.

The text is Fira Sans at its normal width, 11 pt, justified and hyphenated, in a 150 mm column. `=` and `==` are numbered; `===` and `====` look as on the slides. The building blocks shrink with the text: bars, gaps and radii to 55%, frames and shadows only to 85%, so a window stays visible. Figures get small gray captions (tables on top), and the page header carries the title and the current chapter.

For labs:

| Function | Use |
|---|---|
| `lab-info((key, value), …)` | the facts of a lab at a glance: goal, time, what to bring |
| `task(title: none, points: none)[…]` | a numbered task: "Task 1", a title and the points on the right |
| `answer(lines: 3)[solution]` | ruled lines to write on; with `solutions: true`, the solution instead |

One source gives the sheet and the key: put `solutions: sys.inputs.at("solutions", default: "false") == "true"` in the document and compile with `--input solutions=true` for the key (see `example-lab.typ`).

## Building blocks

| Function                                                           | Use                                                                                                                                                                                                                                                 |
|--------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `note`, `tip`, `warning`, `caution`, `important`                   | callouts: `#note([Title])[text]`, title may be `none`                                                                                                                                                                                               |
| `takeaway[…]`                                                      | the one sentence to remember, at the end of a slide                                                                                                                                                                                                 |
| `badge(tone: none)[…]`                                             | inline label at the paragraph size, semibold, rounded 3pt; `tone: "green"` and the other accent names pick the badge background                                                                                                                     |
| `cards([…], […], …)`                                               | side-by-side cards with blue bars; a `*bold*` first line is the card title; `tones: ("pro", "con")` colors the bars green and red; palette names (`"blue"`, `"frost"`, `"purple"`, `"fox"`, …) give variants an identity color, shown in vivid only |
| `stats((tone, [value], [caption]), …)`                             | big numbers with short captions in boxes of equal height; the tone shows in vivid only                                                                                                                                                              |
| `source[…]`                                                        | small gray source line                                                                                                                                                                                                                              |
| `figure-full(image(…))`                                            | a figure that fills the free height of the slide                                                                                                                                                                                                    |
| `screenshot(image(…))`                                             | a screenshot or photo: thin frame, rounded corners, no margin                                                                                                                                                                                       |
| `figure-panel(…)`                                                  | a gray panel behind a figure, for figures side by side                                                                                                                                                                                              |
| `definition`, `theorem`, `lemma`, `corollary`, `example`, `remark` | math environments; `title:`, `label:` and `numbered: false` optional                                                                                                                                                                                |
| `thm-ref(<label>)`                                                 | reference to an environment: “Theorem 2”, or just “2” with `name: false`                                                                                                                                                                            |
| `proof[…]`                                                         | proof, ends with a square                                                                                                                                                                                                                           |

Theorem, lemma and corollary share one counter (as in LaTeX with amsthm); definitions and examples have their own. The counters do not advance on `#pause` steps.

Color rule: **color carries meaning, typography carries structure.** Boxes are for content with a role (callouts, math). Level 3 and 4 headings stay plain type: `===` is semibold at 110% of the body text, `====` a gray semibold run-up line. Math environments carry no color either: a gray box narrower than the paragraph, a run-in title as in amsthm, theorems in italics; callouts keep the full width and the colored line, so width tells content from comment.

## From Quarto

`quarto/` converts a Reveal.js `.qmd` deck written for `reveal/foxberry.scss`. Callouts, `.takeaway`, `.source`, `.notes`, `.card-grid`, `.columns`, `.compact` and `{.chapter-design}` chapter headings become the functions above. Quarto math environments (`#def-`, `#thm-`, `#lem-`, `#cor-`, `#exm-`, `#exr-`, `.proof`, `.remark`) become the matching environments, a `##` heading inside one becomes its title, and `@thm-x` / `-@thm-x` become `thm-ref`.

```sh
pandoc lecture.qmd -f markdown -t typst \
  --lua-filter quarto/qmd2foxberry.lua --template quarto/template.typ \
  -V foxberry=foxberry.typ --syntax-highlighting=idiomatic -o lecture.typ
python3 quarto/fix_tables.py lecture.typ
```

`-V foxberry=` is the path to `foxberry.typ` as seen from `lecture.typ`. `fix_tables.py` removes the figure wrapper Pandoc puts around tables, because Touying requires a caption there.

### Documents from Markdown or Quarto

A `.md` or `.qmd` file becomes a document (`foxberry-doc`) by either route. The front matter takes `title`, `subtitle`, `author`, `date`, `course`, `lang`, `style` (`quiet` or `desk`) and `toc`.

**Pandoc.** The same filter with the document template; `doc.typ`, `core.typ` and `Foxberry.tmTheme` must sit next to the output file, or `-V foxberry-doc=` gives the path to `doc.typ`:

```sh
pandoc notes.md -f markdown -t typst \
  --lua-filter quarto/qmd2foxberry.lua --template quarto/template-doc.typ \
  --syntax-highlighting=idiomatic -o notes.typ
typst compile notes.typ
```

**Quarto.** Copy `quarto/_extensions/` next to the `.qmd` file and render with the `foxberry-typst` format:

```yaml
---
title: Hash functions
course: Cryptography
style: desk
format: foxberry-typst
---
```

```sh
quarto render notes.qmd
```

Quarto parses callouts and math environments into its own nodes before user filters run, so the extension has a filter of its own, `foxberry-quarto.lua`. Callouts, `#def-` / `#thm-` / `#lem-` / `#cor-` / `#exm-` environments, `.proof`, `.remark` and `@thm-x` / `-@thm-x` references become the Foxberry functions. A table caption needs a label (`: Caption {#tbl-name}`); without one Quarto drops it. The extension carries its own copies of `core.typ`, `doc.typ` and `Foxberry.tmTheme`; after changing the originals, copy them into `quarto/_extensions/foxberry/` again.

## Requirements

Typst 0.15 or later. Touying 0.8.0 is downloaded by Typst on first compile.
