// Foxberry for Typst: example deck. Build from this folder:
//   typst compile example.typ                                      (quiet, the lecture style)
//   typst compile --input style=vivid example.typ example-vivid.pdf   (vivid, for popular talks)
//   typst compile --input palette=nightberry example.typ example-nightberry.pdf   (Nightberry, dark)
// (fonts: see README.md)
// (after installing the local package, `#import "@local/foxberry:0.1.0": *` works the same)
#import "foxberry.typ": *
#import "@preview/cetz:0.4.2"
#show: foxberry.with(lang: "en", style: sys.inputs.at("style", default: "quiet"),
  shadow: sys.inputs.at("shadow", default: "soft"), config-info(
  title: [Foxberry for Typst],
  subtitle: [An example deck],
  author: [Foxberry],
))

#title-slide()

= 1. Text and structure

A section slide can carry a short lead paragraph that sets up the chapter.

#text(muted)[Headings · Lists · Callouts · Cards · Tables]

== Headings, lists and callouts

=== Structure without boxes
Typography builds the structure: a level 3 heading is semibold text, a little larger than the paragraph. Color is kept for meaning.

- List markers are gray in quiet and blue in vivid.
- A #badge(tone: "green")[badge] labels a term in the line, at the paragraph size.
- *Bold* marks what the author wants to stress.

#note([Callouts are comments])[They come in five colors, `note`, `tip`, `warning`, `caution` and `important`, and span the full width.]

== Sublists, small headings and short remarks

- A sublist stays close to its item:

  - a blank line before it changes nothing,
  - and the next item keeps its distance from the last subitem.

- Numbered lists nest the same way.

==== A level 4 heading
A small label over a paragraph: gray text in quiet and vivid, tracked capitals in desk.

#tip(none)[A callout without a title is one short remark, marked by its color alone.]

== Cards, tables and the main point

#cards(tones: ("pro", "con"),
  [*For* Passkeys resist phishing: the key is bound to the domain and never leaves the device.],
  [*Against* Recovering an account after losing the device needs its own procedure.],
)

#table(
  columns: 3,
  table.header([Factor], [Example], [Phishing-resistant]),
  [Knowledge], [password, PIN], [no],
  [Possession], [security key], [yes],
  [Inherence], [fingerprint], [with a local match],
)

#takeaway[A `takeaway` closes a slide with the one sentence students should remember.]

== Variants and numbers

#cards(tones: ("blue", "frost", "purple"),
  [*Password* Something you know. Easy to share, easy to steal.],
  [*Phone code* Something you have. A new code every 30 seconds.],
  [*Passkey* A key bound to the site. A fake page gets nothing.],
)

Palette names in `tones` give variants an identity color: vivid shows it, quiet keeps the cards blue.

#stats(
  ("blue", [6], [digits in a typical phone code]),
  ("frost", [30 s], [how long one code stays valid]),
  ("purple", [0], [passwords a passkey sends to the server]),
)

= 2. Mathematics

== Definitions and theorems

#definition(title: [congruence])[
  Integers $a$ and $b$ are *congruent modulo* $n$ when $n | (a - b)$.
]
#theorem(title: [Fermat's little theorem], label: <thm-fermat>)[
  If $p$ is prime and $p divides.not a$, then $a^(p-1) equiv 1 space (mod p)$.
]
#proof[
  The numbers $a, 2a, dots, (p-1)a$ leave distinct nonzero remainders modulo $p$, so their product is congruent to $(p-1)!$.
]
#thm-ref(<thm-fermat>) is the base of the Fermat primality test.

== Figures side by side

#let lattice(c1, c2, cell-color) = cetz.canvas(length: .78cm, {
  import cetz.draw: *
  line((-8.5, 0), (8.5, 0), stroke: 1.5pt + border)
  line((0, -4.5), (0, 5.5), stroke: 1.5pt + border)
  // the fundamental cell spanned by the basis
  line((0, 0), c1, c1.zip(c2).map(((x, y)) => x + y), c2, close: true,
    fill: cell-color.transparentize(80%), stroke: 1pt + cell-color)
  // the same lattice for both bases: integer combinations of (2, -1) and (1, 4)
  for i in range(-12, 13) { for j in range(-12, 13) {
    let p = (i * 2 + j * 1, i * -1 + j * 4)
    if calc.abs(p.at(0)) <= 8.5 and p.at(1) >= -4.5 and p.at(1) <= 5.5 { circle(p, radius: .12, fill: muted, stroke: none) }
  }}
  line((0, 0), c1, stroke: 2.2pt + cell-color, mark: (end: "stealth", fill: cell-color))
  line((0, 0), c2, stroke: 2.2pt + cell-color, mark: (end: "stealth", fill: cell-color))
})

Two drawings next to each other each get a `figure-panel`; a single drawing in the theme colors needs no frame.

#grid(columns: (1fr, 1fr), gutter: 1em,
  figure-panel[#lattice((2, -1), (1, 4), blue-bright) #text(.85em)[good basis: short, nearly orthogonal]],
  figure-panel[#lattice((3, 3), (5, 2), red-bright) #text(.85em)[bad basis: the same lattice, a thin cell]],
)

== Code

```python
def risk(q, z):
    p = 1 - q
    lam = z * q / p
    return 1 - sum(poisson(lam, k) for k in range(z + 1))
```

Code blocks use the `Foxberry.tmTheme` colors at 88% of the paragraph size.

#source[Example adapted from S. Nakamoto, Bitcoin: A Peer-to-Peer Electronic Cash System, 2008.]
