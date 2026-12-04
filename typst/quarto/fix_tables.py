"""Post-process Pandoc's Typst output for Touying.

Tables lose their figure wrapper (Touying requires a caption field there), the
extra rule under the header row and the explicit left alignment (the theme
already sets left + horizon).

Usage: python3 fix_tables.py slides.typ
"""
import re
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
text, opened = re.subn(r"#figure\(\n\s*align\(center\)\[#table\(", "#table(", text)
text, closed = re.subn(r"\)\]\n\s*, kind: table\n\s*\)", ")", text)
text = re.sub(r"\n\s*table\.hline\(\),", "", text)
text = re.sub(r"\n\s*align: \((?:left,)+\),", "", text)
assert opened == closed, (opened, closed)
open(path, "w", encoding="utf-8").write(text)
print(f"tables: {opened}")
