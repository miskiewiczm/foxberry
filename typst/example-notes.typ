// Foxberry for Typst: example lecture notes. Build from this folder:
//   typst compile example-notes.typ                                        (quiet, for print)
//   typst compile --input style=desk example-notes.typ example-notes-desk.pdf   (desk, for the screen)
// (after installing the local package, `#import "@local/foxberry:0.1.0": *` works the same)
#import "foxberry.typ": *
#show: foxberry-doc.with(
  title: [Hash functions],
  subtitle: [Notes to lecture 4],
  author: [Foxberry],
  date: [December 2026],
  course: [Cybersecurity and cryptography],
  lang: "en",
  style: sys.inputs.at("style", default: "quiet"),
  toc: true,
)

= What a hash function is

A hash function takes a message of any length and returns a short string of bits of a fixed length, called a hash or a digest. The same text always gives the same hash, and the smallest change of the text changes the hash beyond recognition.#footnote[This is called the avalanche effect: flipping one input bit flips half of the output bits on average.] A hash works like a fingerprint of a document: it is short, yet in practice unique.

== Three security requirements

From a cryptographic hash function $H$ we expect three properties, from the weakest to the strongest:

- *preimage resistance*: given $y$, nobody can find an $x$ with $H(x) = y$;
- *second preimage resistance*: given $x$, nobody can find another $x'$ with the same hash;
- *collision resistance*: nobody can find any pair $x != x'$ with $H(x) = H(x')$.

#definition(title: [collision])[
  A pair of different messages $x != x'$ is a *collision* of $H$ when $H(x) = H(x')$.
]

Collisions always exist, as there are more messages than hashes. Security does not mean there are none, but that nobody can find one in reasonable time.

#theorem(title: [birthday paradox], label: <thm-birthday>)[
  For a function with an $n$-bit hash, random trials find a collision after about $2^(n slash 2)$ evaluations.
]
#proof[
  Among $k$ random hashes there are $k(k-1) slash 2$ pairs, each colliding with probability $2^(-n)$. The expected number of collisions reaches 1 for $k approx 2^(n slash 2)$.
]

By #thm-ref(<thm-birthday>), a 128-bit hash gives only 64 bits of collision resistance. That is why MD5 (128 bits) is too short today, even without the known attacks.

#note([A hash is not encryption])[A hash cannot be "decrypted": the function has no key and loses information. Sites that promise to "decrypt MD5" look the hash up in tables of popular passwords.]

== Hash functions in practice

#figure(
  table(
    columns: 4,
    table.header([Function], [Hash], [Year], [Status]),
    [MD5], [128 bits], [1992], [broken, collisions in seconds],
    [SHA-1], [160 bits], [1995], [broken (SHAttered, 2017)],
    [SHA-256], [256 bits], [2001], [secure],
    [SHA3-256], [256 bits], [2015], [secure, another construction],
  ),
  caption: [Common hash functions and their state in 2026],
)

In Python, the `hashlib` module computes hashes:

```python
import hashlib

def fingerprint(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()
```

=== Password hashes

A plain hash function is no good for passwords: it is too fast. A graphics card computes billions of SHA-256 hashes a second, so it checks a dictionary of common passwords in no time. Passwords are stored with functions that are slow and memory-hard on purpose, such as #badge(tone: "green")[Argon2] or #badge(tone: "blue")[scrypt], always with a salt.

==== Salt

A salt is a random string stored next to the hash. Two equal passwords then get different hashes, and precomputed tables become useless.

#warning(none)[Do not build your own scheme from SHA-256 and a salt: use a password hashing function from a library.]

= Integrity and signatures

A hash shows whether a file has changed, but only when the hash itself comes from a trusted source. An attacker who replaces the file will replace the hash next to it as well. Message authentication codes and digital signatures, the topic of the next lecture, close that gap.
