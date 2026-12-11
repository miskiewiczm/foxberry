// Pandoc template: Markdown / Quarto (.md, .qmd) -> a Foxberry document (lecture notes, lab).
// -V foxberry-doc=PATH points to doc.typ (default: next to the output file).
// doc.typ, not foxberry.typ: a document needs no Touying.
#import "$if(foxberry-doc)$$foxberry-doc$$else$doc.typ$endif$": *
#let horizontalRule = line(length: 100%, stroke: .5pt + border)
#show: foxberry-doc.with(
  lang: "$if(lang)$$lang$$else$pl$endif$",
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(author)$
  author: [$for(author)$$author$$sep$, $endfor$],
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(course)$
  course: [$course$],
$endif$
$if(style)$
  style: "$style$",
$endif$
$if(toc)$
  toc: true,
$endif$
)

$body$
