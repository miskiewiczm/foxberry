// Foxberry slide theme for Typst, built on Touying 0.8.
// Part of Foxberry, a light Nord theme. MIT license; see LICENSE and THIRD_PARTY_NOTICES.md.
#import "@preview/touying:0.8.0": *
#import "core.typ": *
#import "doc.typ": *
#import "vendor/shadowed/lib.typ": shadow as blur-shadow

// desk: windows cast a real, blurred shadow (vendor/shadowed) instead of the three layers of
// shadowed in core.typ. Light from above: the shadow is moved down and pulled in at the top, so
// the sides get a little and the bottom the most. A slide never breaks, so the unbreakable block
// of the package costs nothing here. The shadow is an image in the PDF (PDF has no blur filter).
// Black, not ink: Typst's SVG blur gets a colored, half-transparent fill wrong at the edge of the
// shape (a lighter band under the window). 15.5% black darkens the desk as much as 20% ink.
#let desk-shadow(radius, fit, body) = {
  let s = blur-shadow(blur: 8pt, dy: 3pt, spread: (top: -1.5pt, x: -.5pt), radius: radius,
    fill: black.transparentize(84.5%), body)
  if fit { box(s) } else { s }
}

// ── Slides ───────────────────────────────────────────────────────────────
// desk: the status bar of the window. A strip of paper with a hairline above, as the flat status
// lines of the terminal themes: lighter than the slide, it closes the window without weighing on
// it. The section in frost, as the directory in the Starship prompt: both say where you are. The
// page number in bold blue text (it read weaker in a pill).
#let desk-bar-h = 28pt
#let desk-bar(self) = align(bottom, block(width: 100%, height: desk-bar-h, fill: paper, stroke: (top: .75pt + border), {
  // no shade: the bar is part of the window, not a thing lying on the slide, and every other
  // shadow falls downward. The hairline stays, as paper and the slide are too close without it
  set text(15pt, ink-2, weight: 600)
  context {
    let n = utils.slide-counter.get().first()
    let total = calc.max(utils.last-slide-counter.final().first(), 1)
    grid(
      columns: (1fr, auto, auto), rows: desk-bar-h, align: left + horizon, inset: (x: 14pt),
      text(frost, utils.display-current-heading(level: 1)),
      text(muted, [#calc.round(100 * n / total)%]),
      grid.cell(inset: (left: 0pt, right: 14pt), text(blue, weight: 700, str(n))),
    )
  }
}))
#let bar(self) = if self.store.style == "desk" { desk-bar(self) } else { align(bottom, block(width: 100%, height: 22pt, fill: surface-2, {
  set text(13pt, ink-2, weight: 600)
  context {
    let n = utils.slide-counter.get().first()
    let total = calc.max(utils.last-slide-counter.final().first(), 1)
    grid(
      columns: (1fr, auto, 39pt), rows: 22pt, align: left + horizon, inset: (x: 12pt),
      utils.display-current-heading(level: 1),
      [#calc.round(100 * n / total)%],
      grid.cell(fill: fox-badge, inset: 0pt, align: center + horizon, text(badge-fg, str(n))),
    )
  }
})) }

#let slide(config: (:), repeat: auto, setting: body => body, composer: auto, ..bodies) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(self, config-page(footer: bar), config-common(
    subslide-preamble: if self.store.style == "desk" {
      // the title bar of the window: a darker field from edge to edge (outset, so it takes no room)
      // with a hairline under it. The section is in the status bar only. The title sits in the
      // middle of the bar: as much room above the capitals as below the baseline (`pad`). It is
      // moved up by the difference from the top margin, and the bar ends that much higher; `below`
      // gives it back, so the slide content starts where the quiet heading leaves it (checked).
      let pad = .8185em          // room above and below the title
      let lift = 24pt - pad      // the top margin is 24pt
      block(width: 100%, below: 1.4em + lift, fill: titlebar, stroke: (bottom: .75pt + border),
        outset: (x: 48pt, top: 24pt), inset: (bottom: pad - lift), {
          move(dy: -lift, text(1.4em, weight: 700, utils.display-current-heading(level: 2)))
          // the bar shades the top of the slide; placed, so it takes no room
          place(bottom + left, dx: -48pt, dy: pad - lift + 7pt, drop-shadow(width: 100% + 96pt))
        })
    } else if self.store.style == "vivid" {
      // a bold, larger title and a short thick foxberry bar instead of a full rule; the same height
      block(width: 100%, below: 1.4em, {
        block(below: .5em, text(1.45em, weight: 700, utils.display-current-heading(level: 2)))
        box(width: 2.6em, height: 6pt, radius: 3pt, fill: fox-bright)
      })
    } else {
      block(
        width: 100%, below: 1.55em, inset: (bottom: .74em), stroke: (bottom: 3pt + fox-line),
        text(1.3em, ink, weight: 600, utils.display-current-heading(level: 2)),
      )
    },
  ))
  touying-slide(self: self, config: config, repeat: repeat, setting: setting, composer: composer, ..bodies)
})

#let title-slide() = touying-slide-wrapper(self => touying-slide(
  self: utils.merge-dicts(self, config-common(freeze-slide-counter: true)),
  if self.store.style == "desk" {
    // the showcase header: window dots, a big bold title, a gray lead
    // (the title in the text color, as the slide titles: big enough without the darkest ink)
    // the author (and date) in gray pills in the bottom right corner, like a signature: the
    // title block on the left, the signature opposite, at any length of the title
    place(bottom + right, { pill(fg: desk-text, self.info.author); if self.info.date != none { h(.5em); pill(fg: desk-text, utils.display-info-date(self)) } })
    align(horizon, {
      block(below: 1.4em, big-dots)
      block(below: 1.05em, text(2.6em, desk-text, weight: 700, par(leading: .45em, self.info.title)))
      if self.info.subtitle != none { text(1.25em, muted, self.info.subtitle) }
    })
  } else if self.store.style == "vivid" {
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
      block(below: 1.1em, text(1.9em, title-fg, weight: 600, self.info.title))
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
    if self.store.style == "desk" {
      // the window dots over a big bold title and the lead in the text color; text the author
      // grays (keywords, #text(muted)[…]) stays gray, a step below the lead
      block(below: 1.3em, big-dots)
      block(below: 1.2em, text(2.6em, desk-text, weight: 700, par(leading: .45em, utils.display-current-heading(level: 1))))
      block(width: 75%, text(1.15em, desk-text, body))
    } else if vivid {
      place(left + horizon, dx: -48pt, rect(width: 18pt, height: 46%, radius: (right: 9pt), fill: fox-bright))
      block(below: 1.2em, text(2.6em, ink, weight: 700, par(leading: .45em, utils.display-current-heading(level: 1))))
      block(width: 75%, text(1.15em, ink-2, body))
    } else {
      block(below: 1.6em, text(2em, title-fg, weight: 600, utils.display-current-heading(level: 1)))
      block(width: 75%, text(1.1em, ink-2, body))
    },
  )
})

// ── Theme ────────────────────────────────────────────────────────────────
// aspect: "16-9" or "16-10". The height stays 600 pt and only the width changes,
// so text sizes and spacing are the same in both formats.
// style: "quiet" (lectures, the default) or "vivid" (popular talks); see Styles above.
// shadow: "soft" (default) or "layers": the window shadows of desk, blurred or in three steps.
#let foxberry(lang: "pl", aspect: "16-9", style: "quiet", shadow: "soft", ..args, body) = {
  if fb-dark and style != "quiet" { panic("palette=nightberry is for the quiet style only, not \"" + style + "\"") }
  if style not in ("quiet", "vivid", "desk") { panic("style must be \"quiet\", \"vivid\" or \"desk\"") }
  // desk window shadows: "soft" blurs (vendor/shadowed), "layers" are the three steps of core.typ,
  // kept as a fallback in case a Typst update breaks the package or its SVG blur
  if shadow not in ("soft", "layers") { panic("shadow must be \"soft\" or \"layers\"") }
  let vivid = style == "vivid"
  let desk = style == "desk"
  let page-width = if aspect == "16-10" { 960pt } else if aspect == "16-9" { 600pt * 16 / 9 } else {
    panic("aspect must be \"16-9\" or \"16-10\"")
  }
  // desk: the text a step lighter than ink, as everything around it is pale (titles too)
  set text(font: sans, stretch: 75%, size: base, fill: if desk { desk-text } else { body-fg }, lang: lang, hyphenate: false)
  set par(leading: .69em, spacing: 1.4em, justify: true,
    justification-limits: (spacing: (min: 75%, max: 130%), tracking: (min: -.008em, max: .012em)))
  // .9em between items: a little more than the .69em between lines, so wrapped items stay apart.
  // Markers are gray: they are structure, and color means a role. Numbers are text, so darker.
  // vivid: markers and numbers in the structure accent
  let marker-color = if vivid { blue-bright } else { subtle }
  // desk: frost dots; numbers as gray line numbers
  set list(indent: .15em, body-indent: .5em, spacing: .9em,
    marker: if desk { (list-dot(fill: frost-bright), list-dot(stroke: 1.2pt + frost-bright)) } else { (list-dot(fill: marker-color), list-dot(stroke: 1.2pt + marker-color)) })
  // nested lists: inside a list, paragraphs are as far apart as items, so a blank line before a
  // sublist (a "wide" list) does not push it away from its item; after a sublist a little more
  // room, so the next item does not stick to the last subitem. The depth is counted in a state,
  // since a show rule set inside a list would also match the list itself. A list whose last item
  // ends with a sublist takes that room back, so the paragraph after it keeps its usual distance
  // (in an item's body, a sublist is still a run of loose items; Typst groups them into a list later).
  let ends-with-list(it) = {
    let body = it.children.last().body
    let parts = if body.has("children") { body.children.filter(c => c != [ ] and c.func() != parbreak) } else { (body,) }
    parts.len() > 0 and parts.last().func() in (list, enum, list.item, enum.item)
  }
  let nested(it) = {
    fb-list-depth.update(d => d + 1)
    { set par(spacing: .9em); it }
    fb-list-depth.update(d => d - 1)
    context if fb-list-depth.get() > 0 { v(.3em) } else if ends-with-list(it) { v(-.3em) }
  }
  show list: nested
  show enum: nested
  set enum(indent: 0em, body-indent: .35em, spacing: .9em,
    numbering: n => if desk { text(font: mono, .95em, subtle, weight: 600, str(n)) } else { text(if vivid { blue } else { muted }, weight: if vivid { 700 } else { 600 }, [#n.]) })
  set strong(delta: 0)
  show strong: set text(weight: 600)
  // Nightberry: bold in the brightest ink, a step above the text (as @markup.strong in dark Neovim)
  show strong: it => if fb-dark { text(ink, it) } else { it }
  show heading: set text(weight: 600)
  show heading: set par(justify: false)
  show link: set text(blue)
  // headings are typography, not boxes (boxes mean content: callouts and math)
  // ###: semibold at 110%, nothing else. No color (color means a role), no rule and no box
  // (boxes mean content). The gap below equals the gap between list items, so the heading
  // does not stick to the first item.
  // vivid: ### in blue and bold, at the same size
  show heading.where(level: 3): it => block(above: 1.4em, below: .9em,
    text(1.1em, if vivid { blue } else if desk { desk-text } else { ink }, weight: if vivid or desk { 700 } else { 600 }, it.body))
  // ####: Condensed like the body text, gray semibold, with room above and below in every style,
  // so it does not stick to its paragraph.
  // desk: a label as in an editor's side panel (EXPLORER, OUTLINE): smaller capitals,
  // tracked, muted; a different texture from ###, so it reads as another level
  show heading.where(level: 4): it => block(above: 1.4em, below: .7em, if desk {
    text(.8em, muted, weight: 600, tracking: .06em, upper(it.body))
  } else { text(1em, heading-4-fg, weight: 600, it.body) })

  // code: inline in green and never bold, blocks at weight 500
  set raw(theme: if fb-dark { "Nightberry.tmTheme" } else { "Foxberry.tmTheme" })
  // desk: inline code is heavier, as it has no background to set it apart, and 4% larger, so its
  // x-height meets Fira Sans Condensed's (measured on the rendered page: 75 px against 78 px)
  show raw.where(block: false): set text(font: mono, size: if desk { 1.3em } else { 1.25em }, weight: if desk { 500 } else { 400 }, fill: green)
  // desk: inline code without a background (on the paper it barely shows, and in a takeaway it
  // breaks the band); the mono font and the color set it apart
  show raw.where(block: false): it => if desk { it } else { box(fill: surface, outset: (y: .22em), inset: (x: .25em), radius: 3pt, it) }
  // 1.1em of the 0.8em Typst gives raw text: code blocks at 88% of the body text
  show raw.where(block: true): set text(font: mono, size: 1.1em, weight: 500)
  // desk: a code block is an editor pane. Its language sits in a tab in the top right corner,
  // placed over the empty end of the first line, so the block is exactly as tall as in quiet.
  // Line numbers take a gray gutter: width, not height
  show raw.where(block: true): it => if desk { block(width: 100%, above: .85em, below: .95em,
    shadowed(block(width: 100%, fill: paper, stroke: .75pt + border, radius: desk-radius, clip: true, inset: (x: .6em, y: .45em), {
      if it.lang != none { place(top + right, dx: .6em + .4pt, dy: -.45em - .4pt,
        box(fill: chrome, radius: (bottom-left: desk-radius), inset: (x: .6em, y: .3em),
          stack(dir: ltr, spacing: .6em, win-dots, text(.72em, muted, weight: 400, it.lang)))) }
      show raw.line: l => box(width: 1.4em, align(right, text(subtle, weight: 400, str(l.number)))) + h(.9em) + l
      it
    }))) } else { block(width: 100%, fill: surface, stroke: .75pt + border, radius: if vivid { vivid-radius } else { 4pt }, inset: (x: .6em, y: .45em), above: .85em, below: .95em, it) }

  show math.equation: set text(font: "Fira Math", fill: purple)
  // displayed formulas stay bare in all styles: they are part of the sentence (desk tried a sheet and a window)

  set table(
    inset: (x: .7em, y: .5em), align: left + horizon,
    // vivid: a blue header row
    // desk: the header shades the first row, as the title bar shades the slide (a gradient fill,
    // so it takes no room; it starts at the ink of drop-shadow and fades within the row's top third)
    fill: (_, y) => if desk { if y == 0 { chrome } else if y == 1 { gradient.linear((color.mix((ink, 16%), (paper, 84%)), 0%), (paper, 32%), (paper, 100%), dir: ttb) } else if calc.even(y) { color.mix(paper, chrome) } else { paper } } else if y == 0 { if vivid { tint(blue-badge, 80%) } else { surface-2 } } else if calc.even(y) { surface },
    // desk: vertical rules between body cells, not in the header (the title bar stays one piece);
    // the window frame closes the outer edges
    stroke: (x, y) => (bottom: if desk { .75pt + border } else if y == 0 { 1.5pt + blue-bright } else { .75pt + border },
      left: if desk and x > 0 and y > 0 { .75pt + border } else { none }),
  )
  // tables at 85% of the body text, like cards; columns: (1fr, …) fills the width,
  // auto columns give a narrower table, which is centered
  show table: set text(.85em)
  // vivid: the table clipped to a box rounded at the top only, so the header gets the corners
  // and the bottom rule stays whole
  // desk: a window with all corners rounded; the frame closes it, so no rule is cut
  show table: it => align(center, if desk { shadowed(fit: true, block(radius: desk-radius, stroke: .75pt + border, clip: true, it)) } else if vivid { block(radius: (top: vivid-radius), clip: true, it) } else { it })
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
      preamble: { fb-style.update(style); fb-soft-shadow.update(if desk and shadow == "soft" { (desk-shadow,) } else { none }) }),
    config-store(style: style),
    ..args,
  )
  body
}
