// Pandoc template: Quarto/Markdown -> Touying slides with the Foxberry theme.
// -V foxberry=PATH points to foxberry.typ (default: next to the output file).
#import "$if(foxberry)$$foxberry$$else$foxberry.typ$endif$": *
#let horizontalRule = line(start: (25%, 0%), end: (75%, 0%), stroke: .75pt + border)
#let divider = horizontalRule
#show: foxberry.with(lang: "$if(lang)$$lang$$else$pl$endif$", config-info(
  title: [$title$],
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(author)$
  author: [$for(author)$$author$$sep$, $endfor$],
$endif$
))

#title-slide()

$body$
