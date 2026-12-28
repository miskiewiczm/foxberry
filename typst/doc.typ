// Foxberry for Typst documents: lecture notes and lab instructions, in the quiet or desk style.
// Part of Foxberry, a light Nord theme. MIT license; see LICENSE and THIRD_PARTY_NOTICES.md.
// The building blocks (callouts, math environments, badges, cards, tables, code) come from the
// shared core, so a fragment of a lecture moves into the notes unchanged.
#import "core.typ": *

// The blocks are tuned for 20.4 pt slide text; on an 11 pt page their sizes shrink to 55%, their
// frames and shadows only to 85%, so a window stays visible (see fb-k in core.typ)
#let doc-k = .55
#let doc-ke = .85
#let doc-radius = desk-radius * doc-k
#let doc-edge = .75pt * doc-ke

#let fb-solutions = state("fb-solutions", false)

// ── Lab building blocks ──────────────────────────────────────────────────
// the facts of a lab at a glance: goal, time, what to bring. A table without a header row.
#let lab-info(..rows) = context {
  let desk = fb-style.get() == "desk"
  let g = grid(columns: (auto, 1fr), column-gutter: 1.2em, row-gutter: .65em,
    ..rows.pos().map(((k, v)) => (text(muted, weight: 600, k), v)).flatten())
  if desk {
    shadowed(block(width: 100%, fill: paper, stroke: doc-edge + border, radius: doc-radius, inset: (x: .9em, y: .75em), g))
  } else {
    block(width: 100%, fill: surface, inset: (x: .9em, y: .75em), g)
  }
}

// a task is structure, not a comment: a run-in heading line, no box. The number counts per document.
// points: shown on the right, as on an exam sheet
#let task-counter = counter("fb-task")
#let task(title: none, points: none, body) = {
  task-counter.step()
  context {
    let desk = fb-style.get() == "desk"
    let pl = text.lang == "pl"
    let word = if pl { "Zadanie" } else { "Task" }
    let n = task-counter.display()
    let label = if desk {
      box(fill: tint(blue-badge, 60%), radius: 3.3pt, inset: (x: .4em), outset: (top: .22em, bottom: .3em),
        text(desk-text, weight: 700, [#word #n]))
    } else { text(blue, weight: 700, [#word #n]) }
    block(above: 1.6em, below: .8em, sticky: true, grid(columns: (1fr, auto), align: (left, right + bottom),
      { label; if title != none { h(.5em); text(weight: 600, title) } },
      if points != none { text(.85em, muted, if pl [#points pkt] else [#points pt]) }))
  }
  body
}

// room to write by hand: ruled lines. With solutions: true the lines give way to the solution.
#let answer(lines: 3, solution) = context {
  if fb-solutions.get() and solution != none {
    let desk = fb-style.get() == "desk"
    let (c, bright, badge) = tone-of("green")
    let head = text(.85em, c, weight: 700, if text.lang == "pl" [Rozwiązanie] else [Solution])
    if desk {
      block(width: 100%, above: .9em, shadowed(block(width: 100%, fill: paper, stroke: doc-edge + tint(badge, 75%),
        radius: doc-radius, inset: (x: .8em, y: .6em), { block(below: .6em, head); solution })))
    } else {
      block(width: 100%, above: .9em, fill: tint(badge, 30%), stroke: (left: 2.5pt + bright),
        inset: (x: .8em, y: .6em), { block(below: .6em, head); solution })
    }
  } else {
    block(width: 100%, above: .9em, below: 1.2em,
      stack(spacing: 0pt, ..range(lines).map(_ => block(width: 100%, height: 2.1em, below: 0pt,
        stroke: (bottom: .5pt + border)))))
  }
}

// ── Document ─────────────────────────────────────────────────────────────
#let foxberry-doc(
  title: none, subtitle: none, author: none, date: none, course: none,
  lang: "pl", style: "quiet", toc: false, solutions: false, chapter-break: false,
  body,
) = {
  if fb-dark { panic("palette=nightberry is for the quiet slides only, not for documents") }
  if style not in ("quiet", "desk") { panic("style must be \"quiet\" or \"desk\"") }
  let desk = style == "desk"
  let text-color = if desk { desk-text } else { ink }

  // quiet prints on white; desk is for the screen: the page is the desk of the slides (bg) and the
  // boxes are off-white windows, which stand out by their color, as at 11 pt the shadows are small
  set page(paper: "a4", margin: (x: 30mm, top: 28mm, bottom: 30mm), fill: if desk { bg } else { white },
    header: context {
      if counter(page).get().first() > 1 {
        let chapters = query(selector(heading.where(level: 1)).before(here()))
        let chapter = if chapters.len() > 0 { chapters.last() } else { none }
        set text(.8em, muted)
        grid(columns: (1fr, auto), title,
          if chapter != none { if chapter.numbering != none [#counter(heading).at(chapter.location()).first(). ]; chapter.body })
        if not desk { v(-.4em); line(length: 100%, stroke: .5pt + border) }
      }
    },
    footer: context {
      let n = counter(page).display()
      if desk {
        align(right, box(fill: blue-badge, radius: 99pt, inset: (x: .6em, y: .25em), text(.8em, desk-text, weight: 600, n)))
      } else { align(center, text(.8em, muted, n)) }
    },
  )
  // Fira Sans at its normal width: condensed suits a slide, not a page read for an hour.
  // A 150 mm column gives about 85 characters a line: long for a book, chosen to keep notes short
  set text(font: sans, size: 11pt, fill: text-color, lang: lang, hyphenate: true)
  set par(leading: .72em, spacing: 1.1em, justify: true)
  set list(indent: .3em, body-indent: .5em, spacing: .7em,
    marker: if desk { (list-dot(fill: frost-bright), list-dot(stroke: 1.05pt + frost-bright)) } else { (list-dot(fill: subtle), list-dot(stroke: 1.05pt + subtle)) })
  set enum(indent: .2em, body-indent: .45em, spacing: .7em,
    numbering: n => if desk { text(font: mono, .95em, subtle, weight: 600, str(n)) } else { text(muted, weight: 600, [#n.]) })
  set strong(delta: 0)
  show strong: set text(weight: 600)
  show link: set text(blue)

  // headings: 1 and 1.1 numbered; ### and #### as on the slides
  set heading(numbering: "1.1")
  show heading: set text(weight: 600)
  show heading: set par(justify: false)
  show heading.where(level: 1): it => {
    if chapter-break { pagebreak(weak: true) }
    block(above: 2.2em, below: 1.1em, sticky: true, {
      // desk: no window dots here; they mark the title block only, once per document
      text(1.45em, if desk { desk-text } else { fox }, weight: if desk { 700 } else { 600 }, {
        if it.numbering != none { counter(heading).display(); h(.5em) }
        it.body
      })
    })
  }
  show heading.where(level: 2): it => block(above: 1.8em, below: .9em, sticky: true,
    text(1.25em, text-color, weight: if desk { 700 } else { 600 }, {
      if it.numbering != none { text(if desk { muted } else { text-color }, counter(heading).display()); h(.55em) }
      it.body
    }))
  show heading.where(level: 3): it => block(above: 1.5em, below: .7em, sticky: true,
    text(1.08em, text-color, weight: if desk { 700 } else { 600 }, it.body))
  show heading.where(level: 4): it => block(above: 1.3em, below: .6em, sticky: true, if desk {
    text(.8em, muted, weight: 600, tracking: .06em, upper(it.body))
  } else { text(1em, muted, weight: 600, it.body) })

  // table of contents: chapters semibold, sections indented, dotted leaders in the border gray
  show outline.entry.where(level: 1): it => block(above: 1em, text(weight: 600, it))
  set outline(indent: 1.6em, depth: 2)

  // code as on the slides
  set raw(theme: "Foxberry.tmTheme")
  show raw.where(block: false): set text(font: mono, size: 1.2em, weight: if desk { 500 } else { 400 }, fill: green)
  show raw.where(block: false): it => if desk { it } else { box(fill: surface, outset: (y: .2em), inset: (x: .2em), radius: 2pt, it) }
  // a host template may style the code block itself (Quarto: a gray fill and an 8 pt inset);
  // the code sits in the theme's own frame below, so the inner block stays bare
  show raw.where(block: true): set block(fill: none, stroke: none, inset: 0pt, radius: 0pt)
  show raw.where(block: true): set text(font: mono, size: 1.1em, weight: 500)
  show raw.where(block: true): it => if desk { block(width: 100%, above: .9em, below: 1em,
    shadowed(block(width: 100%, fill: paper, stroke: doc-edge + border, radius: doc-radius, clip: true, inset: (x: .7em, y: .55em), {
      if it.lang != none { place(top + right, dx: .7em, dy: -.55em,
        box(fill: chrome, radius: (bottom-left: doc-radius), inset: (x: .6em, y: .3em), text(.72em, muted, weight: 400, it.lang))) }
      show raw.line: l => box(width: 1.4em, align(right, text(subtle, weight: 400, str(l.number)))) + h(.9em) + l
      it
    }))) } else { block(width: 100%, fill: surface, stroke: .5pt + border, radius: 3pt, inset: (x: .7em, y: .55em), above: .9em, below: 1em, it) }

  show math.equation: set text(font: "Fira Math", fill: purple)

  set table(inset: (x: .65em, y: .45em), align: left + horizon,
    fill: (_, y) => if desk { if y == 0 { chrome } else if y == 1 { gradient.linear((color.mix((ink, 16%), (paper, 84%)), 0%), (paper, 32%), (paper, 100%), dir: ttb) } else if calc.even(y) { color.mix(paper, chrome) } else { paper } } else if y == 0 { surface-2 } else if calc.even(y) { surface },
    // desk: vertical rules between body cells, not in the header, as on the slides
    stroke: (x, y) => (bottom: if desk { doc-edge + border } else if y == 0 { 1pt + blue-bright } else { .5pt + border },
      left: if desk and x > 0 and y > 0 { doc-edge + border } else { none }))
  show table: set text(.9em)
  show table: it => if desk { shadowed(fit: true, block(radius: doc-radius, stroke: doc-edge + border, clip: true, it)) } else { it }
  show table: set par(justify: false)
  show table.cell.where(y: 0): set text(weight: 600)

  // figures: the caption small and gray; tables take it on top
  show figure.caption: set text(.85em, muted)
  show figure.caption: it => block(width: 100%, { text(weight: 600, { it.supplement; [ ]; context it.counter.display(it.numbering) }); [. ]; it.body })
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(gap: .8em)
  show figure: set block(above: 1.4em, below: 1.4em)
  set footnote.entry(separator: line(length: 25%, stroke: .5pt + border))
  show footnote.entry: set text(.85em)

  show regex("\b[wWzZiIoOuUaA] "): it => context if lang != "pl" or text.font == lower(mono) { it } else { it.text.trim() + sym.space.nobreak }

  fb-style.update(style)
  fb-k.update(doc-k)
  fb-ke.update(doc-ke)
  fb-solutions.update(solutions)

  // title block: course as a small label, the title, a gray subtitle, author and date;
  // quiet closes it with the foxberry rule of the title slide, desk opens it with the window dots
  block(below: 2.4em, {
    if desk { block(below: 1.1em, stack(dir: ltr, spacing: 5pt, ..range(3).map(_ => circle(radius: 4pt, fill: color.mix(fox-bright, fox-badge))))) }
    if course != none { block(below: .9em, text(.8em, muted, weight: 600, tracking: .06em, upper(course))) }
    block(below: .85em, text(2.2em, text-color, weight: 700, hyphenate: false, title))
    if subtitle != none { block(below: 1em, text(1.25em, muted, subtitle)) }
    let meta = (author, date).filter(x => x != none)
    if meta.len() > 0 {
      if desk {
        meta.map(m => box(fill: chrome, radius: 99pt, inset: (x: .7em, y: .3em), text(.9em, desk-text, weight: 600, m))).join(h(.4em))
      } else { text(.95em, muted, meta.join([ · ])) }
    }
    if not desk { block(above: 1.3em, line(length: 3.2em, stroke: 2.5pt + fox-bright)) }
  })
  // the contents title is a label, not a chapter: the size of ## and unnumbered
  if toc { block(below: 2.2em, {
    block(below: 1em, text(1.25em, text-color, weight: if desk { 700 } else { 600 }, if lang == "pl" [Spis treści] else [Contents]))
    outline(title: none)
  }) }
  body
}
