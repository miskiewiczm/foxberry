#!/bin/sh
# foxbox: the checks that need no terminal. Run from anywhere: ./check.sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "zsh syntax"
zsh -n foxbox.plugin.zsh

echo "render.py: the image for a fake 18x40 px cell, 100 columns"
for v in light dark; do
  python3 render.py --variant $v --cell 18x40 --cols 100 --cache "$tmp/cache" --png "$tmp/$v.png" > "$tmp/out"
  set -- $(cat "$tmp/out")
  [ $# -eq 3 ] || { echo "expected 3 fields, got: $*"; exit 1; }
  [ -s "$2" ] && [ -s "$tmp/$v.png" ] || { echo "missing the $v image"; exit 1; }
done
python3 render.py --cell 18x40 --paper zzz --cache "$tmp/cache" 2> /dev/null && { echo "a bad color passed"; exit 1; }

echo "all good"
