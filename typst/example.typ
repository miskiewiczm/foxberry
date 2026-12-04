// Foxberry for Typst: example deck. Build from this folder:
//   typst compile --ignore-system-fonts --font-path FONTS example.typ
// (after installing the local package, `#import "@local/foxberry:0.1.0": *` works the same)
#import "foxberry.typ": *
#show: foxberry.with(lang: "en", config-info(
  title: [Foxberry for Typst],
  subtitle: [An example deck],
  author: [Foxberry],
))

#title-slide()

= 1. Text and structure

A section slide can carry a short lead paragraph that sets up the chapter.

== Headings, lists and callouts

=== Structure without boxes
Level 3 headings are labels, level 4 headings are quiet run-up lines. Boxes are kept for content with a role.

==== Lists
- bullets use the blue accent,
- *bold* marks what the author wants to stress.

#note([Note])[Callouts come in five colors: `note`, `tip`, `warning`, `caution` and `important`.]

== Cards, tables and the main point

#cards(
  [*Accounts and balances*\ The ledger keeps a balance for every account.],
  [*Unspent outputs*\ The ledger keeps amounts that have not been spent yet.],
)

#table(
  columns: (1fr, 1fr, 1fr),
  table.header([Property], [Proof of work], [Proof of stake]),
  [Resource], [computing power], [locked funds],
  [Finality], [growing, never full], [after finalization],
)

#takeaway[A `takeaway` closes a slide with the one sentence students should remember.]

= 2. Mathematics

== Definitions and theorems

#definition(title: [congruence])[
  Integers $a$ and $b$ are *congruent modulo* $n$ when $n | (a - b)$, written $a equiv b space (mod n)$.
]
#theorem(title: [Fermat's little theorem], label: <thm-fermat>)[
  If $p$ is prime and $p divides.not a$, then $a^(p-1) equiv 1 space (mod p)$.
]
#proof[
  The numbers $a, 2a, dots, (p-1)a$ leave distinct nonzero remainders modulo $p$, so their product is congruent to $(p-1)!$.
]
#thm-ref(<thm-fermat>) is the base of the Fermat primality test.

== Code

```python
def risk(q, z):
    p = 1 - q
    lam = z * q / p
    return 1 - sum(poisson(lam, k) for k in range(z + 1))
```

#source[Example adapted from S. Nakamoto, Bitcoin: A Peer-to-Peer Electronic Cash System, 2008.]
