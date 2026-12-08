// Foxberry slide theme for Typst, built on Touying 0.8.
// Part of Foxberry, a light Nord theme. MIT license; see LICENSE and THIRD_PARTY_NOTICES.md.
#import "@preview/touying:0.8.0": *

// ── Colors ───────────────────────────────────────────────────────────────
#let bg = rgb("#ECEFF4")
#let surface = rgb("#E5E9F0")
#let surface-2 = rgb("#D8DEE9")
#let border = rgb("#C8CEDA")
#let ink = rgb("#2E3440")
#let ink-2 = rgb("#3B4252")
#let muted = rgb("#6A7488")
#let subtle = rgb("#8E97A8") // list bullets; the palette's dim gray (line numbers, hints)
#let blue = rgb("#5374B3")
#let blue-bright = rgb("#658ACD")
#let green = rgb("#4E8044")
#let green-bright = rgb("#619756")
#let yellow = rgb("#967044")
#let yellow-bright = rgb("#AD8455")
#let orange = rgb("#B15E37")
#let orange-bright = rgb("#CC7248")
#let red = rgb("#BE525A")
#let red-bright = rgb("#DA656D")
#let purple = rgb("#986393")
#let fox = rgb("#A35E75")
#let fox-bright = rgb("#BC7890")
#let fox-badge = rgb("#DEC0CC")
// badge backgrounds (dark text on top), the same as $fb-X-badge in Reveal
#let blue-badge = rgb("#A7BDD4")
#let green-badge = rgb("#AAC396")
#let yellow-badge = rgb("#E5C4A1")
#let orange-badge = rgb("#DEAB9B")
#let red-badge = rgb("#D5989E")
#let purple-badge = rgb("#CAB0C6")
#let fox-line = color.mix(fox-bright, fox-badge, space: rgb)
#let purple-bright = rgb("#B077AB")
#let frost = rgb("#36816F")
#let frost-bright = rgb("#489784")
#let frost-badge = rgb("#B6D3D2")

#let sans = "Fira Sans" // the Condensed width is selected with stretch: 75%
#let mono = "Iosevka SS04"
#let base = 20.4pt

// ── Styles ───────────────────────────────────────────────────────────────
// foxberry(style: "quiet") is the lecture style: color only for meaning, typography for structure.
// foxberry(style: "vivid") is for popular talks: tinted rounded boxes, colored headings and markers,
// identity colors for variants. Both use the same functions and the same sizes, so a deck can
// switch styles without any slide changing its layout. The building blocks read the style from
// this state; the slide functions read it from self.store.
#let fb-style = state("fb-style", "quiet")
#let vivid-radius = 6pt
// a badge color mixed into the slide background: a tinted surface for vivid boxes
#let tint(c, p) = color.mix((c, p), (bg, 100% - p), space: rgb)
// a tone = (text, bar, badge). pro and con mean an assessment and show in both styles;
// the palette names mean an identity (variants, options) and show only in vivid
#let fb-tones = (
  blue: (blue, blue-bright, blue-badge), frost: (frost, frost-bright, frost-badge),
  green: (green, green-bright, green-badge), yellow: (yellow, yellow-bright, yellow-badge),
  orange: (orange, orange-bright, orange-badge), red: (red, red-bright, red-badge),
  purple: (purple, purple-bright, purple-badge), fox: (fox, fox-bright, fox-badge),
  pro: (green, green-bright, green-badge), con: (red, red-bright, red-badge),
)
#let tone-of(name) = {
  if name not in fb-tones { panic("unknown tone \"" + name + "\"; use pro, con or a palette name: " + fb-tones.keys().filter(k => k not in ("pro", "con")).join(", ")) }
  fb-tones.at(name)
}
// boxes of equal height in a row: each maker gets a height (auto when measuring). Vivid boxes are
// rounded, which grid cells cannot be, so the row measures them and draws all at the tallest height.
#let equal-row(gutter: 16pt, makers) = layout(size => {
  let n = makers.len()
  let w = (size.width - gutter * (n - 1)) / n
  let h = calc.max(..makers.map(m => measure(m(auto), width: w).height))
  grid(columns: (1fr,) * n, gutter: gutter, ..makers.map(m => m(h)))
})
// a round marker with a glyph before a vivid callout title. It is placed, so in the layout it takes
// the height of a capital letter: a vivid callout is as tall as a quiet one. The glyph is centered
// by its ink ("bounds"), not by the font metrics, so "i" and "!" sit in the middle.
#let glyph-dot(glyph, c) = box(width: 1.15em, height: .69em, place(center + horizon,
  box(width: 1.15em, height: 1.15em, radius: 50%, fill: c,
    align(center + horizon, text(.72em, white, weight: 700, top-edge: "bounds", bottom-edge: "bounds", glyph)))))
// the palette as a stripe along the bottom edge of the vivid title slide
#let palette-stripe(height: 14pt) = grid(columns: (1fr,) * 7, rows: height,
  ..(blue-bright, frost-bright, green-bright, yellow-bright, orange-bright, red-bright, fox-bright).map(c => rect(width: 100%, height: 100%, fill: c)))

// ── Building blocks ──────────────────────────────────────────────────────
// quiet: a gray box with a line on the left. vivid: a tinted rounded box, the line clipped to its
// corners, and a round glyph before the title. Same sizes and insets in both.
#let callout(tone, glyph, title, body) = context {
  let (c, bright, badge) = tone-of(tone)
  if fb-style.get() == "vivid" {
    block(width: 100%, above: 1.15em, fill: tint(badge, 45%), radius: vivid-radius, clip: true,
      // the line is a column here, so the inset is smaller by its width: the text gets the same width as in quiet
      grid(columns: (4.5pt, 1fr), grid.cell(fill: bright)[], block(width: 100%, inset: (left: .7em - 4.5pt, right: .7em, y: .6em),
        text(.85em, { set par(leading: .75em); if title != none {
          // a grid centers the dot on the title line (text edges are cap height and baseline)
          block(below: 1.1em, grid(columns: (auto, 1fr), column-gutter: .45em, align: horizon,
            glyph-dot(glyph, bright), text(c, weight: 700, title)))
        }; body }))))
  } else {
    block(
      width: 100%, above: 1.15em, fill: surface, stroke: (left: 4.5pt + bright), inset: (x: .7em, y: .6em),
      text(.85em, { set par(leading: .75em); if title != none { block(below: 1.1em, text(c, weight: 600, title)) }; body }),
    )
  }
}
#let note = callout.with("blue", "i")
#let tip = callout.with("green", "✓")
#let warning = callout.with("yellow", "!")
#let caution = callout.with("orange", "!")
#let important = callout.with("red", "!")

// vivid: the loudest box on the slide, a strong blue tint and semibold text, at the same size
#let takeaway(body) = context if fb-style.get() == "vivid" {
  block(width: 100%, fill: tint(blue-badge, 75%), radius: vivid-radius, inset: (x: .8em, y: .6em), text(weight: 600, body))
} else {
  block(width: 100%, fill: surface, stroke: (left: 4.5pt + blue-bright), inset: (x: .8em, y: .6em), body)
}
// big numbers with short captions, for "in numbers" slides; all boxes have the same height.
// #stats(("blue", [6], [digits in a phone code]), ("green", [0], [passwords sent]))
// The tone is an identity color, so quiet draws the number in ink with a blue rule.
#let stats(..items) = context {
  let vivid = fb-style.get() == "vivid"
  equal-row(items.pos().map(((tone, value, caption)) => h => {
    let (c, bright, badge) = if vivid { tone-of(tone) } else { (ink, blue-bright, none) }
    block(width: 100%, height: h, fill: if vivid { tint(badge, 35%) } else { surface },
      radius: if vivid { vivid-radius } else { 0pt }, inset: (x: .8em, y: .9em), {
        block(below: .9em, text(3em, c, weight: if vivid { 700 } else { 600 }, value))
        block(width: 100%, height: 4pt, radius: if vivid { 2pt } else { 0pt }, fill: bright, below: .55em)
        text(.85em, ink-2, caption)
      })
  }))
}
// a figure that takes all the free height of the slide
#let figure-full(img) = block(width: 100%, height: 1fr, align(center + horizon, img))
// a gray panel for drawings side by side, so they read as separate pictures;
// a single drawing in the theme colors needs no frame
// screenshots and photos have their own white background: a thin frame and rounded
// corners, no margin, so the picture keeps its size; the frame color is that of code blocks
#let screenshot(img) = context block(stroke: .75pt + border, radius: if fb-style.get() == "vivid" { vivid-radius } else { 4pt }, clip: true, img)
#let figure-panel(body) = context block(width: 100%, fill: surface, radius: if fb-style.get() == "vivid" { vivid-radius } else { 4pt }, inset: .5em, align(center, body))
// list bullet; not called `dot`, which would hide the math symbol in $a dot b$
#let list-dot(..args) = box(baseline: -.16em, circle(radius: .17em, ..args))
// inline label at the paragraph size; outset, not inset, so the line spacing stays the same
#let badge-fills = (blue: blue-badge, frost: frost-badge, green: green-badge, yellow: yellow-badge, orange: orange-badge,
  red: red-badge, purple: purple-badge, fox: fox-badge)
#let badge(tone: none, body) = box(
  fill: if tone == none { surface-2 } else { badge-fills.at(tone) },
  radius: 3pt, inset: (x: .3em), outset: (y: .18em), text(ink, weight: 600, body))
#let source(body) = block(above: 1.1em, text(.55em, muted, { set par(justify: false); body }))
// cards are equal by default: one blue bar for all, the information color (as note);
// the color never depends on the position, since the order of cards means nothing.
// tones: ("pro", "con", none, …) for arguments for and against, in the callout colors: pro as
// tip (green), con as important (red). Palette names ("blue", "frost", "purple", …) give variants
// an identity color chosen by the author; vivid shows it, quiet draws such a card blue.
// The bar is a block inside the card, not a top stroke: a stroke is centered on the edge, so its
// ends would stick out past the fill by half its width.
#let cards(tones: (), ..items) = context {
  let vivid = fb-style.get() == "vivid"
  let card-tone(i) = {
    let t = tones.at(i, default: none)
    if t == none { tone-of("blue") } else if vivid or t in ("pro", "con") { tone-of(t) } else { let _ = tone-of(t); tone-of("blue") }
  }
  if vivid {
    // rounded, tinted cards; the title takes the tone's text color
    equal-row(items.pos().enumerate().map(((i, body)) => h => {
      let (c, bright, badge) = card-tone(i)
      block(width: 100%, height: h, fill: tint(badge, 40%), radius: vivid-radius, clip: true, {
        block(width: 100%, height: 4.5pt, fill: bright, below: 0pt)
        block(width: 100%, inset: .68em, text(.85em, { set par(justify: false); show strong: it => block(below: 1.15em, text(c, weight: 700, it.body)); body }))
      })
    }))
  } else {
    // grid cells keep the cards at equal height
    grid(
      columns: (1fr,) * items.pos().len(), gutter: 16pt,
      ..items.pos().enumerate().map(((i, body)) => grid.cell(fill: surface, inset: 0pt, {
        block(width: 100%, height: 4.5pt, below: 0pt, fill: card-tone(i).at(1))
        block(width: 100%, inset: .68em,
          text(.85em, { set par(justify: false); show strong: it => block(below: 1.15em, it); body }))
      })),
    )
  }
}

// ── Math environments ────────────────────────────────────────────────────
// Names follow the document language. Theorem, lemma and corollary share one
// counter (as in LaTeX with amsthm); definitions and examples count separately.
#let thm-names = (
  pl: (definition: "Definicja", theorem: "Twierdzenie", lemma: "Lemat", corollary: "Wniosek",
    example: "Przykład", remark: "Uwaga", proof: "Dowód"),
  en: (definition: "Definition", theorem: "Theorem", lemma: "Lemma", corollary: "Corollary",
    example: "Example", remark: "Remark", proof: "Proof"),
)
#let thm-counters = (
  definition: counter("fb-definition"), theorem: counter("fb-theorem"), lemma: counter("fb-theorem"),
  corollary: counter("fb-theorem"), example: counter("fb-example"), remark: none,
)
#let thm-name(kind) = context thm-names.at(text.lang, default: thm-names.en).at(kind)

// Math environments are content, not comments, so they carry no color: color belongs to the
// callouts, and an orange theorem next to an orange caution suggests a link that is not there.
// The kind shows in the word, theorems (lemmas, corollaries) are set in italics, and the box is
// narrower than the paragraph, like displayed math; callouts keep the full width and the line.
// vivid gives each kind a color (definition blue, theorems purple like math, example green,
// remark yellow), a tinted rounded box and a top bar, so environments do not look like callouts
#let env-tones = (definition: "blue", theorem: "purple", lemma: "purple", corollary: "purple",
  example: "green", remark: "yellow")
#let math-indent = 1.6em
#let math-inset = .7em

// title: shown in parentheses, e.g. definition(title: [group])[…]; numbered: false drops the number;
// label: <thm-name> makes the block a target for thm-ref(<thm-name>)
#let mathblock(kind, title: none, numbered: true, label: none, body) = {
  let c = if numbered { thm-counters.at(kind) } else { none }
  if c != none { c.step() }
  if label != none [#metadata(kind)#label]
  context {
    let vivid = fb-style.get() == "vivid"
    let (tc, tbright, tbadge) = tone-of(env-tones.at(kind))
    // the size and leading of a paragraph: an environment is content, not a comment
    let content = {
      // run-in title, as in amsthm: "Theorem 2 (Regev). Let …"
      text(fill: if vivid { tc } else { ink }, weight: if vivid { 700 } else { 600 }, {
        thm-name(kind)
        if c != none { [ #c.display()] }
        if title != none { [ (#title)] }
        [.]
      })
      h(.4em)
      if kind in ("theorem", "lemma", "corollary") { emph(body) } else { body }
    }
    block(width: 100%, above: 1.15em, below: 1.15em, breakable: false, pad(x: math-indent, if vivid {
      block(width: 100%, fill: tint(tbadge, 35%), radius: vivid-radius, clip: true, {
        // the bar takes its height from the top inset, so the box is as tall as in quiet
        block(width: 100%, height: 4pt, fill: tbright, below: 0pt)
        block(width: 100%, inset: (x: math-inset, top: .55em - 4pt, bottom: .55em), content)
      })
    } else {
      block(width: 100%, fill: surface, inset: (x: math-inset, y: .55em), content)
    }))
  }
}
// reference to a labelled environment, linked to the block: "Theorem 2", or "2" with name: false
// (Polish declines the noun, so "na mocy twierdzenia #thm-ref(<thm-x>, name: false)")
#let thm-ref(target, name: true) = context {
  let m = query(target).first()
  let n = thm-counters.at(m.value).at(m.location()).first()
  link(m.location(), if name [#thm-name(m.value) #n] else [#n])
}
#let definition = mathblock.with("definition")
#let theorem = mathblock.with("theorem")
#let lemma = mathblock.with("lemma")
#let corollary = mathblock.with("corollary")
#let example = mathblock.with("example")
#let remark = mathblock.with("remark")

// proof: no box, as in amsthm; the text lines up with the text of the environment above,
// "Proof." in gray italics at the start and a square at the end of the last line
#let proof(title: none, body) = block(width: 100%, above: .7em, below: 1.15em,
  pad(x: math-indent + math-inset, {
    text(muted, style: "italic", { thm-name("proof"); if title != none [ (#title)]; [.] })
    h(.4em)
    body
    [#h(1fr)#box(width: .5em, height: .5em, fill: muted)]
  }),
)

// ── Slides ───────────────────────────────────────────────────────────────
#let bar(self) = align(bottom, block(width: 100%, height: 22pt, fill: surface-2, {
  set text(13pt, ink-2, weight: 600)
  context {
    let n = utils.slide-counter.get().first()
    let total = calc.max(utils.last-slide-counter.final().first(), 1)
    grid(
      columns: (1fr, auto, 39pt), rows: 22pt, align: left + horizon, inset: (x: 12pt),
      utils.display-current-heading(level: 1),
      [#calc.round(100 * n / total)%],
      grid.cell(fill: fox-badge, inset: 0pt, align: center + horizon, text(ink, str(n))),
    )
  }
}))

#let slide(config: (:), repeat: auto, setting: body => body, composer: auto, ..bodies) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(self, config-page(footer: bar), config-common(
    subslide-preamble: if self.store.style == "vivid" {
      // a bold, larger title and a short thick foxberry bar instead of a full rule; the same height
      block(width: 100%, below: 1.4em, {
        block(below: .5em, text(1.45em, weight: 700, utils.display-current-heading(level: 2)))
        box(width: 2.6em, height: 6pt, radius: 3pt, fill: fox-bright)
      })
    } else {
      block(
        width: 100%, below: 1.55em, inset: (bottom: .74em), stroke: (bottom: 3pt + fox-line),
        text(1.3em, weight: 600, utils.display-current-heading(level: 2)),
      )
    },
  ))
  touying-slide(self: self, config: config, repeat: repeat, setting: setting, composer: composer, ..bodies)
})

#let title-slide() = touying-slide-wrapper(self => touying-slide(
  self: utils.merge-dicts(self, config-common(freeze-slide-counter: true)),
  if self.store.style == "vivid" {
    // the subtitle as a small foxberry eyebrow above a big dark title, the palette along the bottom edge
    place(bottom + left, dx: -48pt, dy: 34pt, box(width: 100% + 96pt, palette-stripe()))
    align(horizon, {
      if self.info.subtitle != none { block(below: .8em, text(.9em, fox, weight: 700, tracking: .12em, upper(self.info.subtitle))) }
      block(below: 1.2em, text(2.6em, ink, weight: 700, par(leading: .45em, self.info.title)))
      box(width: 3em, height: 8pt, radius: 4pt, fill: fox-bright)
      block(above: 1.2em, text(1.1em, ink-2, self.info.author))
    })
  } else {
    align(horizon, {
      block(below: 1.1em, text(1.9em, fox, weight: 600, self.info.title))
      block(text(1.2em, ink-2, weight: 600, self.info.subtitle))
      block(above: 1.6em, width: 100%, inset: (top: 1em), stroke: (top: 6pt + fox-bright), text(ink-2, self.info.author))
    })
  },
))

#let section-slide(config: (:), body) = touying-slide-wrapper(self => {
  let vivid = self.store.style == "vivid"
  touying-slide(
    // vivid: the whole page in a foxberry tint, a thick rounded bar at the left edge, a big bold title
    self: utils.merge-dicts(self, config-page(footer: bar, ..if vivid { (fill: tint(fox-badge, 55%)) }),
      config-common(subslide-preamble: none)),
    config: config,
    setting: it => { set par(justify: false); align(horizon, it) },
    if vivid {
      place(left + horizon, dx: -48pt, rect(width: 18pt, height: 46%, radius: (right: 9pt), fill: fox-bright))
      block(below: 1.2em, text(2.6em, ink, weight: 700, par(leading: .45em, utils.display-current-heading(level: 1))))
      block(width: 75%, text(1.15em, ink-2, body))
    } else {
      block(below: 1.6em, text(2em, fox, weight: 600, utils.display-current-heading(level: 1)))
      block(width: 75%, text(1.1em, ink-2, body))
    },
  )
})

// ── Theme ────────────────────────────────────────────────────────────────
// aspect: "16-9" or "16-10". The height stays 600 pt and only the width changes,
// so text sizes and spacing are the same in both formats.
// style: "quiet" (lectures, the default) or "vivid" (popular talks); see Styles above.
#let foxberry(lang: "pl", aspect: "16-9", style: "quiet", ..args, body) = {
  if style not in ("quiet", "vivid") { panic("style must be \"quiet\" or \"vivid\"") }
  let vivid = style == "vivid"
  let page-width = if aspect == "16-10" { 960pt } else if aspect == "16-9" { 600pt * 16 / 9 } else {
    panic("aspect must be \"16-9\" or \"16-10\"")
  }
  set text(font: sans, stretch: 75%, size: base, fill: ink, lang: lang, hyphenate: false)
  set par(leading: .69em, spacing: 1.4em, justify: true,
    justification-limits: (spacing: (min: 75%, max: 130%), tracking: (min: -.008em, max: .012em)))
  // .9em between items: a little more than the .69em between lines, so wrapped items stay apart.
  // Markers are gray: they are structure, and color means a role. Numbers are text, so darker.
  // vivid: markers and numbers in the structure accent
  let marker-color = if vivid { blue-bright } else { subtle }
  set list(indent: .15em, body-indent: .5em, spacing: .9em,
    marker: (list-dot(fill: marker-color), list-dot(stroke: 1.2pt + marker-color)))
  set enum(indent: 0em, body-indent: .35em, spacing: .9em,
    numbering: n => text(if vivid { blue } else { muted }, weight: if vivid { 700 } else { 600 }, [#n.]))
  set strong(delta: 0)
  show strong: set text(weight: 600)
  show heading: set text(weight: 600)
  show heading: set par(justify: false)
  show link: set text(blue)
  // headings are typography, not boxes (boxes mean content: callouts and math)
  // ###: semibold at 110%, nothing else. No color (color means a role), no rule and no box
  // (boxes mean content). The gap below equals the gap between list items, so the heading
  // does not stick to the first item.
  // vivid: ### in blue and bold, at the same size
  show heading.where(level: 3): it => block(above: 1.4em, below: .9em,
    text(1.1em, if vivid { blue } else { ink }, weight: if vivid { 700 } else { 600 }, it.body))
  // ####: Condensed like the body text, gray semibold
  show heading.where(level: 4): it => block(above: 1em, below: .5em, text(1em, muted, weight: 600, it.body))

  // code: inline in green and never bold, blocks at weight 500
  set raw(theme: "Foxberry.tmTheme")
  show raw.where(block: false): set text(font: mono, size: 1.25em, weight: 400, fill: green)
  show raw.where(block: false): it => box(fill: surface, outset: (y: .22em), inset: (x: .25em), radius: 3pt, it)
  // 1.1em of the 0.8em Typst gives raw text: code blocks at 88% of the body text
  show raw.where(block: true): set text(font: mono, size: 1.1em, weight: 500)
  show raw.where(block: true): it => block(width: 100%, fill: surface, stroke: .75pt + border, radius: if vivid { vivid-radius } else { 4pt }, inset: (x: .6em, y: .45em), above: .85em, below: .95em, it)

  show math.equation: set text(font: "Fira Math", fill: purple)

  set table(
    inset: (x: .7em, y: .5em), align: left + horizon,
    // vivid: a blue header row
    fill: (_, y) => if y == 0 { if vivid { tint(blue-badge, 80%) } else { surface-2 } } else if calc.even(y) { surface },
    stroke: (_, y) => (bottom: if y == 0 { 1.5pt + blue-bright } else { .75pt + border }),
  )
  // tables at 85% of the body text, like cards; columns: (1fr, …) fills the width,
  // auto columns give a narrower table, which is centered
  show table: set text(.85em)
  // vivid: the table clipped to a box rounded at the top only, so the header gets the corners
  // and the bottom rule stays whole
  show table: it => align(center, if vivid { block(radius: (top: vivid-radius), clip: true, it) } else { it })
  show table: set par(leading: .5em, justify: false)
  show table.cell.where(y: 0): set text(weight: 600)

  // Polish typography: a non-breaking space after one-letter words, except in code
  show regex("\b[wWzZiIoOuUaA] "): it => context if lang != "pl" or text.font == lower(mono) { it } else { it.text.trim() + sym.space.nobreak }

  show: touying-slides.with(
    config-page(width: page-width, height: 600pt, fill: bg, margin: (x: 48pt, top: 24pt, bottom: 34pt), header: none, footer: none, footer-descent: 0pt),
    config-common(slide-fn: slide, new-section-slide-fn: section-slide, receive-body-for-new-section-slide-fn: true,
      breakable: false, detect-overflow: true,
      // Touying turns *strong* into its own bold (700) alert; the theme's strong is semibold (600)
      show-strong-with-alert: false,
      // environment counters must not advance on every #pause step
      frozen-counters: (counter("fb-definition"), counter("fb-theorem"), counter("fb-example")),
      // the building blocks read the style from this state
      preamble: fb-style.update(style)),
    config-store(style: style),
    ..args,
  )
  body
}
