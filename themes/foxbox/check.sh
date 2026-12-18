#!/bin/sh
# foxbox: the checks that need no terminal. Run from anywhere: ./check.sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "zsh syntax"
zsh -n foxbox.plugin.zsh

echo "render.py: images for a fake 18x40 px cell, 100 columns"
python3 render.py --cell 18x40 --cols 100 --cache "$tmp/cache" --png "$tmp/png" > "$tmp/out"
set -- $(cat "$tmp/out")
[ $# -eq 6 ] || { echo "expected 6 fields, got: $*"; exit 1; }
for f in left mid right shadow; do
  [ -s "$tmp/png/foxbox-$f.png" ] || { echo "missing foxbox-$f.png"; exit 1; }
done
python3 render.py --cell 18x40 --paper zzz --cache "$tmp/cache" 2> /dev/null && { echo "a bad color passed"; exit 1; }

echo "all good"
