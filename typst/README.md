# Foxberry for Typst

A slide theme for [Typst](https://typst.app) built on [Touying](https://touying-typ.github.io) 0.8: the Foxberry palette, Fira Sans Condensed, math environments and a Pandoc route from Quarto.

![The same slides in Reveal.js (left) and Typst (right)](../docs/img/slides.png)

| File | What it is |
|---|---|
| `foxberry.typ` | the theme |
| `Foxberry.tmTheme` | code highlighting, the same file as `themes/bat/Foxberry.tmTheme` |
| `example.typ` | an example deck that uses every building block |
| `typst.toml` | package manifest, for installing the theme as `@local/foxberry` |
| `quarto/` | Pandoc filter, template and table fix for converting `.qmd` decks |
| `FOXBERRY-TYPST.md` | rules for agents (and people) writing decks with the theme (Polish) |

## Fonts

Fonts are not distributed with Foxberry. Install these (Fira Sans Condensed from Google Fonts, `.ttf`):

- Fira Sans Condensed: Regular, Italic, SemiBold, SemiBoldItalic (body text)
- Fira Sans SemiBold (level 3 headings)
- [Fira Math](https://github.com/firamath/firamath) Regular
- [Iosevka](https://github.com/be5invis/Iosevka) SS04 (code)

If the system has only one release of each font, `typst compile deck.typ` is enough. If it has several (Fira in both `.otf` and `.ttf`, or Fira Sans *Extra* Condensed, whose files misreport their width), Typst mixes files from different releases and semibold headings come out narrower. Then make a folder with one symlink per font file listed above and compile with `--ignore-system-fonts --font-path that-folder`: no copies, and the same result on every computer.

## Use

Copy `foxberry.typ` and `Foxberry.tmTheme` next to the deck:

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
typst watch --root . --ignore-system-fonts --font-path fonts lecture.typ
```

`--root` must include the folder with `foxberry.typ` when the deck sits in a subfolder and imports `../foxberry.typ`.

Options of `foxberry.with(…)`:

- `lang: "pl"` (default) or `"en"`: names of the math environments and the Polish non-breaking space after one-letter words;
- `aspect: "16-9"` (default) or `"16-10"`: the height stays 600 pt and only the width changes, so text sizes are the same in both.

### As a local package

```sh
# run in this folder (typst/); macOS:
mkdir -p ~/Library/Application\ Support/typst/packages/local/foxberry
ln -s "$PWD" ~/Library/Application\ Support/typst/packages/local/foxberry/0.1.0
```
On Linux the folder is `~/.local/share/typst/packages/local/foxberry`. Then `#import "@local/foxberry:0.1.0": *` works from any folder.

## Building blocks

| Function | Use |
|---|---|
| `note`, `tip`, `warning`, `caution`, `important` | callouts: `#note([Title])[text]`, title may be `none` |
| `takeaway[…]` | the one sentence to remember, at the end of a slide |
| `cards([…], […], …)` | side-by-side cards; a `*bold*` first line is the card title |
| `source[…]` | small gray source line |
| `figure-full(image(…))` | a figure that fills the free height of the slide |
| `definition`, `theorem`, `lemma`, `corollary`, `example`, `remark` | math environments; `title:`, `label:` and `numbered: false` optional |
| `thm-ref(<label>)` | reference to an environment: “Theorem 2”, or just “2” with `name: false` |
| `proof[…]` | proof, ends with a square |

Theorem, lemma and corollary share one counter (as in LaTeX with amsthm); definitions and examples have their own. The counters do not advance on `#pause` steps.

Color rule: **color carries meaning, typography carries structure.** Boxes are for content with a role (callouts, math). Level 3 and 4 headings stay plain type: `===` is a letter-spaced label in capitals, `====` a gray run-up line.

## From Quarto

`quarto/` converts a Reveal.js `.qmd` deck written for `reveal/foxberry.scss`. Callouts, `.takeaway`, `.source`, `.notes`, `.card-grid`, `.columns`, `.compact` and `{.chapter-design}` chapter headings become the functions above. Quarto math environments (`#def-`, `#thm-`, `#lem-`, `#cor-`, `#exm-`, `#exr-`, `.proof`, `.remark`) become the matching environments, a `##` heading inside one becomes its title, and `@thm-x` / `-@thm-x` become `thm-ref`.

```sh
pandoc lecture.qmd -f markdown -t typst \
  --lua-filter quarto/qmd2foxberry.lua --template quarto/template.typ \
  -V foxberry=foxberry.typ --syntax-highlighting=idiomatic -o lecture.typ
python3 quarto/fix_tables.py lecture.typ
```

`-V foxberry=` is the path to `foxberry.typ` as seen from `lecture.typ`. `fix_tables.py` removes the figure wrapper Pandoc puts around tables, because Touying requires a caption there.

## Requirements

Typst 0.15 or later. Touying 0.8.0 is downloaded by Typst on first compile.
