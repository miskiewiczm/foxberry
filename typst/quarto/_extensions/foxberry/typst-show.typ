// doc.typ, not foxberry.typ: a document needs no Touying
#import "doc.typ": foxberry-doc, note, tip, warning, caution, important, takeaway, badge, cards, definition, theorem, lemma, corollary, example, remark, proof, thm-ref, lab-info, task, answer, source
#show: foxberry-doc.with(
  lang: "$if(lang)$$lang$$else$pl$endif$",
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(by-author)$
  author: [$for(by-author)$$it.name.literal$$sep$, $endfor$],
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
