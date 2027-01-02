// Foxberry for Typst: the palette and the building blocks shared by the slides (foxberry.typ)
// and the documents (doc.typ). Part of Foxberry, a light Nord theme. MIT license.
// ── Colors ───────────────────────────────────────────────────────────────
// Two palettes: Foxberry (light, the default) and Nightberry (dark, quiet slides only):
// typst compile --input palette=nightberry. The palette is chosen when the file is compiled (a
// document cannot set it), so a whole deck is one or the other. Nightberry is the dark Nord of the
// terminal themes: the original pastels serve as text and as bars (on the dark slide
// they need no darkening; only red is lifted for text, as Nord's #BF616A has 3:1), and the badges
// are those pastels with dark text, as the mode labels of its lualine. The text is the dimmed
// terminal text #BFC5D2, the titles and bold the brightest Snow Storm, so brightness carries the
// hierarchy, as darkness does on the light slide.
#let fb-palette = sys.inputs.at("palette", default: "foxberry")
#if fb-palette not in ("foxberry", "nightberry") { panic("palette must be \"foxberry\" or \"nightberry\", not \"" + fb-palette + "\"") }
#let fb-dark = fb-palette == "nightberry"
#let fb-color(light, dark) = if fb-dark { rgb(dark) } else { rgb(light) }
#let bg = fb-color("#ECEFF4", "#2E3440")
#let surface = fb-color("#E5E9F0", "#3B4252")
#let surface-2 = fb-color("#D8DEE9", "#434C5E")
#let border = fb-color("#C8CEDA", "#4C566A")
#let ink = fb-color("#2E3440", "#ECEFF4")
#let ink-2 = fb-color("#3B4252", "#BFC5D2")
#let muted = fb-color("#6A7488", "#9AA3B5")
#let subtle = fb-color("#8E97A8", "#6C7891") // list bullets; the palette's dim gray (line numbers, hints)
#let blue = fb-color("#5374B3", "#81A1C1")
#let blue-bright = fb-color("#658ACD", "#81A1C1")
#let green = fb-color("#4E8044", "#A3BE8C")
#let green-bright = fb-color("#619756", "#A3BE8C")
#let yellow = fb-color("#967044", "#EBCB8B")
#let yellow-bright = fb-color("#AD8455", "#EBCB8B")
#let orange = fb-color("#B15E37", "#D08770")
#let orange-bright = fb-color("#CC7248", "#D08770")
#let red = fb-color("#BE525A", "#D57780")
#let red-bright = fb-color("#DA656D", "#BF616A")
#let purple = fb-color("#986393", "#B48EAD")
#let fox = fb-color("#A35E75", "#C68B9D")
#let fox-bright = fb-color("#BC7890", "#C68B9D")
#let fox-badge = fb-color("#DEC0CC", "#C68B9D")
// badge backgrounds (dark text on top), the same as $fb-X-badge in Reveal
#let blue-badge = fb-color("#A7BDD4", "#81A1C1")
#let green-badge = fb-color("#AAC396", "#A3BE8C")
#let yellow-badge = fb-color("#E5C4A1", "#EBCB8B")
#let orange-badge = fb-color("#DEAB9B", "#D08770")
#let red-badge = fb-color("#D5989E", "#D57780")
#let purple-badge = fb-color("#CAB0C6", "#B48EAD")
// text roles that differ between the palettes. Foxberry: the text is ink, the title of the title and
// section slides foxberry, #### the muted gray. Nightberry: the text steps back to #BFC5D2 and the
// titles come forward in ink (foxberry turned almost pink there and outshouted the deck); #### is
// brighter than the text, as a muted gray read as faded next to it
#let body-fg = if fb-dark { ink-2 } else { ink }
#let title-fg = if fb-dark { ink } else { fox }
#let heading-4-fg = if fb-dark { rgb("#D8DEE9") } else { muted }
// text on a badge color: dark in both palettes
#let badge-fg = rgb("#2E3440")
#let fox-line = color.mix(fox-bright, fox-badge, space: rgb)
#let purple-bright = fb-color("#B077AB", "#B48EAD")
#let frost = fb-color("#36816F", "#8FBCBB")
#let frost-bright = fb-color("#489784", "#8FBCBB")
#let frost-badge = fb-color("#B6D3D2", "#8FBCBB")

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
// Scale of the building blocks. Their pt sizes are tuned for the 20.4 pt slide text; a document
// (foxberry-doc) sets smaller values. fb-k scales sizes (bars, radii, gaps), fb-ke the edges
// (frames and shadows), which shrink less, so a window stays visible next to smaller text.
// The slides keep 1 and 1. fb-u and fb-e need context, as all blocks that use them have.
#let fb-k = state("fb-k", 1.0)
#let fb-ke = state("fb-ke", 1.0)
#let fb-u(x) = x * fb-k.get()
#let fb-e(x) = x * fb-ke.get()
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
#let equal-row(gutter: auto, makers) = context layout(size => {
  let gutter = if gutter == auto { fb-u(16pt) } else { gutter }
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

// ── desk ─────────────────────────────────────────────────────────────
// the language of the Foxberry showcase: surfaces instead of lines. Boxes are windows: lighter
// paper (the editor background), a thin frame, rounded corners, a soft shadow, and a title bar
// in the tab-bar color. Color comes in pastel patches (pills, title bars), never in lines.
// windows: an off-white. The editor background (#EFF2F6) was too close to the desk (#ECEFF4): on a
// projector and on an 11 pt page the windows faded into it; pure white was too literal and too bright
#let paper = rgb("#F8F9FB")
#let chrome = rgb("#DFE3EA") // Zed / VS Code tab bar, panels
#let titlebar = rgb("#D1D6E0") // the title bar of a window, as in kitty, Zed and VS Code
#let rail = rgb("#C9D0DC")   // lualine section B, separators
#let fb-list-depth = state("fb-list-depth", 0) // how deep in nested lists (see show list)
// a list in an environment (definition, theorem…) stands as far from the text above as from the
// text below, 1.15em as the environment from the slide: text between two lists then sits in the
// middle and belongs to neither (on a slide a list keeps the item spacing above, so its lead-in
// stays with it). Only the outer list; sublists keep their spacing. Own depth count, as doc.typ
// has no fb-list-depth.
#let fb-env-list-depth = state("fb-env-list-depth", 0)
#let env-list(it) = {
  fb-env-list-depth.update(d => d + 1)
  context if fb-env-list-depth.get() == 1 { block(above: 1.15em, below: 1.15em, it) } else { it }
  fb-env-list-depth.update(d => d - 1)
}
#let desk-text = rgb("#434C5E") // Nord 2: all text in desk, titles included, a step lighter than ink
#let desk-radius = 8pt
// Typst has no blur: three transparent layers under the window, wider only at the bottom (outset),
// make the shadow, in three even steps (about 15%, 10.3% and 5.3% ink) of 1.125pt, counted from the
// outer edge of the .75pt frame, which covers .375pt of the first layer. Outset takes no room, so a window is as tall as the box it replaces, and nothing
// is measured, so a show rule can wrap its own element. fit: true for tables and pictures, which
// are narrower than the slide (a box takes the width of its content, a block the full width).
// The desk slides swap this for a real blur (vendor/shadowed, set in foxberry.typ): the state holds
// (function,) or none, so core.typ needs no import and the documents and Quarto keep the layers.
// The function gets the radius, fit and body.
#let fb-soft-shadow = state("fb-soft-shadow", none)
#let shadowed(radius: auto, fit: false, body) = context {
  let radius = if radius == auto { fb-u(desk-radius) } else { radius }
  let soft = fb-soft-shadow.get()
  if soft != none { return (soft.first())(radius, fit, body) }
  let layer = if fit { box } else { block }
  layer(fill: ink.transparentize(94.7%), radius: radius, outset: (bottom: fb-e(3.75pt), x: fb-e(.35pt)),
    layer(fill: ink.transparentize(94.7%), radius: radius, outset: (bottom: fb-e(2.625pt)),
      layer(fill: ink.transparentize(94.7%), radius: radius, outset: (bottom: fb-e(1.5pt)), body)))
}
#let win-dots = context box(height: .5em, align(horizon, stack(dir: ltr, spacing: fb-u(4.5pt),
  ..range(3).map(_ => circle(radius: fb-u(3.8pt), fill: rgb("#BCC4D1"))))))
// a window: title bar with three dots and an optional title, then the body on paper
#let window(title: none, inset: (x: .7em, y: .55em), fill: paper, body) = context shadowed(
  block(width: 100%, radius: fb-u(desk-radius), stroke: fb-e(.75pt) + border, fill: fill, clip: true, {
    block(width: 100%, fill: chrome, inset: (x: .65em, y: .42em), below: 0pt,
      grid(columns: (auto, 1fr), column-gutter: .8em, align: horizon, win-dots,
        text(.72em, muted, font: mono, if title != none { title } else { [] })))
    block(width: 100%, inset: inset, body)
  }))
// a rounded label, as the PL / EN switch of the showcase
#let pill(fill: chrome, fg: ink, body) = box(fill: fill, radius: 99pt, inset: (x: .75em, y: .42em), text(fg, weight: 600, body))
// the three window dots, larger, as a quiet mark on the title and section slides
// a soft shadow cast downward: a gradient from a faint ink to nothing. The title bar shades the
// slide below it; the status bar (desk-bar in foxberry.typ) has only a hairline
#let drop-shadow(width: 100%, height: auto) = context rect(width: width, height: if height == auto { fb-u(7pt) } else { height }, stroke: none,
  fill: gradient.linear(ink.transparentize(84%), ink.transparentize(100%), dir: ttb))
// in foxberry, between bright and badge: the one brand accent of desk, a color with no other role there
#let big-dots = stack(dir: ltr, spacing: 9pt, ..range(3).map(_ => circle(radius: 7pt, fill: color.mix(fox-bright, fox-badge))))

// ── Building blocks ──────────────────────────────────────────────────────
// quiet: a gray box with a line on the left. vivid: a tinted rounded box, the line clipped to its
// corners, and a round glyph before the title. Same sizes and insets in both.
#let callout(tone, glyph, title, body) = context {
  let (c, bright, badge) = tone-of(tone)
  if fb-style.get() == "desk" {
    // a window whose title bar takes the meaning color. The gap between the title and the body
    // (1.1em of the small text in quiet) is split between the bar and the body. The bar takes the
    // same half above the title, so the title sits in its middle (with .6em above, it sat ~1 pt low);
    // the callout is ~1.3 pt shorter than in quiet. The body keeps its inset: the bar's shadow needs it.
    let small(x) = text(.85em, { set par(leading: .75em); x })
    let half = .85 * 1.1em / 2
    // a window like the others, but quiet: a light wash in the title bar and a frame in the same hue
    block(width: 100%, above: 1.15em, shadowed(block(width: 100%, radius: fb-u(desk-radius), stroke: fb-e(.75pt) + tint(badge, 75%), fill: paper, clip: true,
      if title != none {
        block(width: 100%, below: 0pt, fill: tint(badge, 25%), stroke: (bottom: fb-e(.75pt) + tint(badge, 45%)), inset: (x: .7em, top: half, bottom: half),
          small(grid(columns: (auto, 1fr), column-gutter: .45em, align: horizon, glyph-dot(glyph, bright), text(c, weight: 700, title))))
        // the title bar shades the body, as it does the slide (place takes no room)
        block(width: 100%, inset: (x: .7em, top: half, bottom: .6em), {
          place(top + left, dx: -.7em, dy: -half, drop-shadow(width: 100% + 1.4em, height: fb-u(6pt)))
          small(body)
        })
      } else {
        // no title: the paper of a titled callout without its bar, the glyph dot before the text
        // (desk draws no colored lines). Also good, kept as an option: the whole body in the
        // title bar's wash, without the dot:
        //   block(width: 100%, fill: tint(badge, 25%), inset: (x: .7em, y: .6em), small(body))
        block(width: 100%, inset: (x: .7em, y: .6em), small(grid(columns: (auto, 1fr), column-gutter: .55em, glyph-dot(glyph, bright), body)))
      })))
  } else if fb-style.get() == "vivid" {
    block(width: 100%, above: 1.15em, fill: tint(badge, 45%), radius: fb-u(vivid-radius), clip: true,
      // the line is a column here, so the inset is smaller by its width: the text gets the same width as in quiet
      grid(columns: (fb-u(4.5pt), 1fr), grid.cell(fill: bright)[], block(width: 100%, inset: (left: .7em - fb-u(4.5pt), right: .7em, y: .6em),
        text(.85em, { set par(leading: .75em); if title != none {
          // a grid centers the dot on the title line (text edges are cap height and baseline)
          block(below: 1.1em, grid(columns: (auto, 1fr), column-gutter: .45em, align: horizon,
            glyph-dot(glyph, bright), text(c, weight: 700, title)))
        }; body }))))
  } else {
    block(
      width: 100%, above: 1.15em, fill: surface, stroke: (left: fb-u(4.5pt) + bright), inset: (x: .7em, y: .6em),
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
#let takeaway(body) = context if fb-style.get() == "desk" {
  // the loudest window: a light blue tint and medium text (semibold stood out too much next to the
  // tint, the frame and the shadow). The left inset adds the width of
  // the quiet line, so the text keeps exactly the same width
  shadowed(block(width: 100%, fill: tint(blue-badge, 30%), stroke: fb-e(.75pt) + border, radius: fb-u(desk-radius),
    inset: (left: .8em + fb-u(4.5pt), right: .8em, y: .6em), text(weight: 500, body)))
} else if fb-style.get() == "vivid" {
  block(width: 100%, fill: tint(blue-badge, 75%), radius: fb-u(vivid-radius), inset: (x: .8em, y: .6em), text(weight: 600, body))
} else {
  block(width: 100%, fill: surface, stroke: (left: fb-u(4.5pt) + blue-bright), inset: (x: .8em, y: .6em), body)
}
// big numbers with short captions, for "in numbers" slides; all boxes have the same height.
// #stats(("blue", [6], [digits in a phone code]), ("green", [0], [passwords sent]))
// The tone is an identity color, so quiet draws the number in ink with a blue rule.
#let stats(..items) = context {
  let vivid = fb-style.get() == "vivid"
  if fb-style.get() == "desk" {
    // a window per number: a dark number, a short pill in the identity color
    return equal-row(items.pos().map(((tone, value, caption)) => h => {
      let (c, bright, badge) = tone-of(tone)
      shadowed(block(width: 100%, height: h, fill: paper, stroke: fb-e(.75pt) + border, radius: fb-u(desk-radius), inset: (x: .8em, y: .9em), {
        block(below: .9em, text(3em, ink, weight: 700, value))
        block(width: 2.6em, height: fb-u(4pt), radius: fb-u(2pt), fill: bright, below: .55em)
        text(.85em, ink-2, caption)
      }))
    }))
  }
  equal-row(items.pos().map(((tone, value, caption)) => h => {
    let (c, bright, badge) = if vivid { tone-of(tone) } else { (ink, blue-bright, none) }
    block(width: 100%, height: h, fill: if vivid { tint(badge, 35%) } else { surface },
      radius: if vivid { fb-u(vivid-radius) } else { 0pt }, inset: (x: .8em, y: .9em), {
        block(below: .9em, text(3em, c, weight: if vivid { 700 } else { 600 }, value))
        block(width: 100%, height: fb-u(4pt), radius: if vivid { fb-u(2pt) } else { 0pt }, fill: bright, below: .55em)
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
#let screenshot(img) = context if fb-style.get() == "desk" {
  shadowed(fit: true, block(stroke: fb-e(.75pt) + border, radius: fb-u(desk-radius), clip: true, img))
} else { block(stroke: fb-e(.75pt) + border, radius: if fb-style.get() == "vivid" { fb-u(vivid-radius) } else { fb-u(4pt) }, clip: true, img) }
#let figure-panel(body) = context if fb-style.get() == "desk" {
  shadowed(block(width: 100%, fill: paper, stroke: fb-e(.75pt) + border, radius: fb-u(desk-radius), inset: .5em, align(center, body)))
} else { block(width: 100%, fill: surface, radius: if fb-style.get() == "vivid" { fb-u(vivid-radius) } else { fb-u(4pt) }, inset: .5em, align(center, body)) }
// list bullet; not called `dot`, which would hide the math symbol in $a dot b$
#let list-dot(..args) = box(baseline: -.16em, circle(radius: .17em, ..args))
// inline label at the paragraph size; outset, not inset, so the line spacing stays the same.
// The outset is asymmetric: the box of a text line ends at the baseline, so the bottom needs room
// for descenders and Polish ogoneks (g, p, ą reach .26em), the top a little less to look centered.
// desk: the colors tinted to 60%, as the card pills, so a label does not shout on pale paper
#let badge-fills = (blue: blue-badge, frost: frost-badge, green: green-badge, yellow: yellow-badge, orange: orange-badge,
  red: red-badge, purple: purple-badge, fox: fox-badge)
#let badge(tone: none, body) = context {
  let desk = fb-style.get() == "desk"
  let fill = if tone == none { surface-2 } else { badge-fills.at(tone) }
  box(fill: if desk and tone != none { tint(fill, 60%) } else { fill },
    radius: fb-u(3pt), inset: (x: .3em), outset: (top: .22em, bottom: .3em),
    text(if desk { desk-text } else if tone != none { badge-fg } else { ink }, weight: 600, body))
}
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
    if t == none { tone-of("blue") } else if vivid or fb-style.get() == "desk" or t in ("pro", "con") { tone-of(t) } else { let _ = tone-of(t); tone-of("blue") }
  }
  if fb-style.get() == "desk" {
    // windows; the bold title becomes a pastel pill, like a prompt segment. The pill uses outset,
    // so the line is as tall as in quiet, and the space of the quiet bar stays empty.
    equal-row(items.pos().enumerate().map(((i, body)) => h => {
      let (c, bright, badge) = card-tone(i)
      shadowed(block(width: 100%, height: h, fill: paper, stroke: fb-e(.75pt) + border, radius: fb-u(desk-radius), clip: true, {
        v(fb-u(4.5pt))
        block(width: 100%, inset: .68em, text(.85em, { set par(justify: false)
          // the pill at 60% of the badge color: the full color was heavy next to the pastel callout bars
          let pill-radius = fb-u(4pt)
          show strong: it => block(below: 1.15em, box(fill: tint(badge, 60%), radius: pill-radius, inset: (x: .45em), outset: (y: .3em), text(desk-text, weight: 700, it.body)))
          body }))
      }))
    }))
  } else if vivid {
    // rounded, tinted cards; the title takes the tone's text color
    equal-row(items.pos().enumerate().map(((i, body)) => h => {
      let (c, bright, badge) = card-tone(i)
      block(width: 100%, height: h, fill: tint(badge, 40%), radius: fb-u(vivid-radius), clip: true, {
        block(width: 100%, height: fb-u(4.5pt), fill: bright, below: 0pt)
        block(width: 100%, inset: .68em, text(.85em, { set par(justify: false); show strong: it => block(below: 1.15em, text(c, weight: 700, it.body)); body }))
      })
    }))
  } else {
    // grid cells keep the cards at equal height
    grid(
      columns: (1fr,) * items.pos().len(), gutter: fb-u(16pt),
      ..items.pos().enumerate().map(((i, body)) => grid.cell(fill: surface, inset: 0pt, {
        block(width: 100%, height: fb-u(4.5pt), below: 0pt, fill: card-tone(i).at(1))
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
// desk: a definition in frost (a new term), theorems in blue (a claim), a remark in foxberry
// (an aside from the author; the bronze yellow reads weakest as text); math itself stays purple
#let desk-env-tones = (definition: "frost", theorem: "blue", lemma: "blue", corollary: "blue",
  example: "green", remark: "fox")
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
    // desk colors the run-in title like vivid (definition blue, theorems purple, example green,
    // remark yellow); the window itself stays neutral
    let colored = vivid or fb-style.get() == "desk"
    let (tc, tbright, tbadge) = tone-of((if fb-style.get() == "desk" { desk-env-tones } else { env-tones }).at(kind))
    // the size and leading of a paragraph: an environment is content, not a comment
    let content = {
      // run-in title, as in amsthm: "Theorem 2 (Regev). Let …"
      text(fill: if colored { tc } else { ink }, weight: if colored { 700 } else { 600 }, {
        thm-name(kind)
        if c != none { [ #c.display()] }
        if title != none { [ (#title)] }
        [.]
      })
      h(.4em)
      show list: env-list
      show enum: env-list
      if kind in ("theorem", "lemma", "corollary") { emph(body) } else { body }
    }
    block(width: 100%, above: 1.15em, below: 1.15em, breakable: false, pad(x: math-indent, if fb-style.get() == "desk" {
      shadowed(block(width: 100%, fill: paper, stroke: fb-e(.75pt) + border, radius: fb-u(desk-radius), inset: (x: math-inset, y: .55em), content))
    } else if vivid {
      block(width: 100%, fill: tint(tbadge, 35%), radius: fb-u(vivid-radius), clip: true, {
        // the bar takes its height from the top inset, so the box is as tall as in quiet
        block(width: 100%, height: fb-u(4pt), fill: tbright, below: 0pt)
        block(width: 100%, inset: (x: math-inset, top: .55em - fb-u(4pt), bottom: .55em), content)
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

