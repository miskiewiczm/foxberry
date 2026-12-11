// Foxberry for Typst: example lab instructions. Build from this folder:
//   typst compile example-lab.typ                                          (the sheet for students)
//   typst compile --input solutions=true example-lab.typ example-lab-key.pdf   (with the solutions)
// add --input style=desk for the screen version
#import "foxberry.typ": *
#show: foxberry-doc.with(
  title: [Passwords and hash functions],
  subtitle: [Lab 4],
  course: [Cybersecurity and cryptography],
  lang: "en",
  style: sys.inputs.at("style", default: "quiet"),
  solutions: sys.inputs.at("solutions", default: "false") == "true",
)

#lab-info(
  ([Goal], [Compute file hashes, observe the avalanche effect and compare the speed of SHA-256 and Argon2.]),
  ([Time], [90 minutes]),
  ([You need], [a terminal with `openssl` and Python 3.10 or newer, the `argon2-cffi` package]),
  ([Hand in], [this sheet with your answers]),
)

= File hashes

#task(title: [A first hash], points: 2)[
  Create a file with one sentence and compute its SHA-256 hash:

  ```sh
  echo "Alice has a cat" > a.txt
  openssl dgst -sha256 a.txt
  ```

  How many hexadecimal characters does the hash have, and how many bits is that?

  #answer(lines: 2)[64 hexadecimal characters, 4 bits each: 256 bits.]
]

#task(title: [The avalanche effect], points: 3)[
  Change one letter in the file ("Alice has a car") and compute the hash again. Compare both hashes.

  + How many characters agree at the same positions?
  + How many would you expect for two random hashes?

  #answer(lines: 3)[A few characters agree (about 4 of 64), as many as for random hashes: each position agrees with probability 1/16.]
]

#tip(none)[To compare them, try `diff <(echo $H1 | fold -w1) <(echo $H2 | fold -w1)`.]

= Passwords

#task(title: [Speed], points: 5)[
  Measure in Python how many SHA-256 hashes and how many Argon2 hashes (default parameters) your computer computes in a second. Fill in the table.

  #table(
    columns: (1fr, 1fr, 1fr),
    table.header([Function], [Hashes a second], [Time of one hash]),
    [SHA-256], [], [],
    [Argon2id], [], [],
  )

  How many times longer does checking a dictionary of 10 million passwords take with Argon2?

  #answer(lines: 3)[Typically SHA-256: a few million a second, Argon2id: a few dozen. The ratio is about $10^5$, so a dictionary checked in seconds with SHA-256 takes days with Argon2.]
]
