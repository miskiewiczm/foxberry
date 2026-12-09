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

if command -v nvim > /dev/null; then
  echo "foxline: no globals but the standard ones (a local function used above its definition is one)"
  FOXLINE="$PWD/nvim/lua/foxline/init.lua" nvim --headless -u NONE -l /dev/stdin << 'EOF'
local f = assert(loadfile(os.getenv("FOXLINE")))
local jutil, vmdef = require("jit.util"), require("jit.vmdef")
local allowed = {}
for _, n in ipairs({ "vim", "io", "os", "math", "table", "string", "debug", "package", "pairs", "ipairs",
  "pcall", "require", "tonumber", "tostring", "type", "select", "error", "assert", "print", "next" }) do
  allowed[n] = true
end
local bad = {}
local function walk(fn)
  local i = 0
  while true do
    local k = jutil.funck(fn, -(i + 1))
    if k == nil then break end
    if type(k) == "proto" then walk(k) end
    i = i + 1
  end
  local pc = 1
  while true do
    local ins = jutil.funcbc(fn, pc)
    if not ins then break end
    local op = vmdef.bcnames:sub(bit.band(ins, 0xff) * 6 + 1, bit.band(ins, 0xff) * 6 + 6):gsub("%s", "")
    if op == "GGET" or op == "GSET" then
      local name = jutil.funck(fn, -bit.rshift(ins, 16) - 1)
      if op == "GSET" or not allowed[name] then bad[#bad + 1] = op .. " " .. tostring(name) end
    end
    pc = pc + 1
  end
end
walk(f)
if #bad > 0 then
  io.stderr:write("unexpected globals: " .. table.concat(bad, ", ") .. "\n")
  os.exit(1)
end
EOF
fi

echo "all good"
