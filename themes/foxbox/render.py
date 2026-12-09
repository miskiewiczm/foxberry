#!/usr/bin/env python3
"""foxbox renderer: the images of the prompt box, sent with the kitty graphics protocol.

The box is a 3-slice, one cell high: a left cap, a middle and a right cap. A fourth image is
the soft shadow on the line below. Everything is drawn at the real cell size in pixels, so the
corners are round and not oval, and the middle at the exact width of the window, so the
terminal never scales the box: a 1 px image stretched with linear filtering darkens toward its
ends, where the samples mix with the transparent edge of the texture.

Two transmissions are written to the cache and sent separately by foxbox.plugin.zsh:
  base  the caps; they depend on the colors and the cell size
  mid   the middle and the shadow for one width, with their own image ids (MID_ID and
        SHADOW_ID + columns)
Sending an image under an id the terminal already holds replaces it and deletes all its
placements, so a new width must not reuse the ids of an earlier one.

Standard library only: PNG through zlib, smooth edges through supersampling.

  render.py [--variant light|dark] [--paper RGB] [--border RGB] [--shadow RGB] [--shadow-alpha A]
            [--cell WxH --cols N] [--png DIR] [--probe]

Prints "base-key base-file mid-key mid-file mid-id shadow-id". Exit status 2: the terminal does not
report its size in pixels. --probe prints "cols rows cell-width cell-height" and exits.
--png DIR also writes the four images as PNG files, for a look at them; with --cell and
--cols it needs no terminal.
"""
import argparse
import base64
import fcntl
import hashlib
import os
import struct
import sys
import termios
import zlib

# image ids: an arbitrary block ("F0B" for foxbox), far from the small ids other programs pick
LEFT_ID, RIGHT_ID = 0x0F0B0001, 0x0F0B0002
MID_ID, SHADOW_ID = 0x0F0B1000, 0x0F0B2000  # + columns

# Foxberry: the box is the paper of the slide windows, a shade lighter than the terminal
# background; the frame is the gray of the window dots; the shadow is ink fading to nothing
VARIANTS = {
    "light": {"paper": "F3F5F9", "border": "BCC4D1", "shadow": "2E3440", "shadow_alpha": 0.18},
    "dark": {"paper": "3B4252", "border": "4C566A", "shadow": "0B0E14", "shadow_alpha": 0.40},
}
SUPERSAMPLE = 4  # samples per pixel along each axis
RADIUS = .25     # corner radius, as a share of the cell height
SHADOW_DEPTH = .4  # how far the shadow reaches below the box, as a share of the cell height
# part of the cache keys: raise it whenever the drawing changes, or old images stay in the cache
DRAWING = 2


# ── PNG ──────────────────────────────────────────────────────────────────────

def png(width, height, rows):
    """RGBA PNG from `height` rows of `width` (r, g, b, a) tuples"""
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    raw = b"".join(b"\0" + bytes(c for px in row for c in px) for row in rows)
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def rgb(hex_color):
    h = hex_color.lstrip("#")
    if len(h) != 6:
        raise ValueError(f"not a color: {hex_color!r} (use RRGGBB)")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


# ── Shapes ───────────────────────────────────────────────────────────────────

def in_left_rounded(x, y, height, radius, inset):
    """Is (x, y) inside a rectangle that starts at x = inset, spans y = inset .. height - inset,
    goes on to the right without end, and has rounded left corners?"""
    top, bottom, r = inset, height - inset, radius - inset
    if y < top or y > bottom or x < inset:
        return False
    if x >= inset + r:
        return True
    cx = inset + r
    cy = top + r if y < top + r else bottom - r if y > bottom - r else None
    return cy is None or (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def box_pixel(x, y, height, radius, paper, border):
    """One pixel of the left cap: a 1 px frame around the paper, supersampled"""
    n = SUPERSAMPLE
    r = g = b = hits = 0
    for i in range(n):
        for j in range(n):
            sx, sy = x + (i + .5) / n, y + (j + .5) / n
            if not in_left_rounded(sx, sy, height, radius, 0):
                continue
            c = paper if in_left_rounded(sx, sy, height, radius, 1) else border
            r += c[0]; g += c[1]; b += c[2]; hits += 1
    if not hits:
        return (0, 0, 0, 0)
    return (round(r / hits), round(g / hits), round(b / hits), round(255 * hits / (n * n)))


def images(cw, ch, cols, colors):
    """left cap, middle, right cap and shadow, each as (width, height, rows)"""
    paper, border, shadow = rgb(colors["paper"]), rgb(colors["border"]), rgb(colors["shadow"])
    # the corner must end inside the cap, or the middle would cut a piece of the curve
    radius = max(2, min(ch / 2, round(ch * RADIUS), cw - 2))
    left = [[box_pixel(x, y, ch, radius, paper, border) for x in range(cw)] for y in range(ch)]
    right = [row[::-1] for row in left]
    mid_w = max(cols - 4, 1) * cw  # a free column at each side of the box, plus the two caps
    mid = [[row[-1]] * mid_w for row in left]  # the last column of the cap: frame and paper
    # the shadow spans the whole box and fades downward and, under the corners, toward its ends,
    # as the shadow of a rounded box does
    alpha, depth = colors["shadow_alpha"], ch * SHADOW_DEPTH
    shade_w = max(cols - 2, 1) * cw
    ramp = radius + depth
    def smooth(t):
        t = min(max(t, 0.0), 1.0)
        return t * t * (3 - 2 * t)
    across = [smooth((x + .5) / ramp) * smooth((shade_w - x - .5) / ramp) for x in range(shade_w)]
    down = [(1 - y / depth) ** 2 if y < depth else 0 for y in range(ch)]
    shade = [[shadow + (round(255 * alpha * a * d),) for a in across] for d in down]
    return (cw, ch, left), (mid_w, ch, mid), (cw, ch, right), (shade_w, ch, shade)


# ── Terminal ─────────────────────────────────────────────────────────────────

def terminal_size(path="/dev/tty"):
    """(cols, rows, cell width, cell height) from TIOCGWINSZ, or None without pixel sizes"""
    try:
        with open(path) as tty:
            rows, cols, xp, yp = struct.unpack("HHHH", fcntl.ioctl(tty, termios.TIOCGWINSZ, b"\0" * 8))
    except OSError:
        return None
    if not (rows and cols and xp and yp):
        return None
    return cols, rows, xp // cols, yp // rows


def transmission(image_id, image):
    """kitty graphics: transmit a PNG (a=t, no placement), in chunks of 4096, quietly (q=2)"""
    data = base64.b64encode(png(*image)).decode()
    out = []
    for k in range(0, len(data), 4096):
        more = int(k + 4096 < len(data))
        head = f"a=t,f=100,i={image_id},q=2,m={more}" if k == 0 else f"m={more}"
        out.append(f"\033_G{head};{data[k:k + 4096]}\033\\")
    return "".join(out)


def write_atomic(path, text):
    with open(path + ".tmp", "w") as f:
        f.write(text)
    os.replace(path + ".tmp", path)


# ── Main ─────────────────────────────────────────────────────────────────────

def main():
    ap = argparse.ArgumentParser(description="foxbox: images of the prompt box")
    ap.add_argument("--variant", choices=VARIANTS, default="light")
    ap.add_argument("--paper")
    ap.add_argument("--border")
    ap.add_argument("--shadow")
    ap.add_argument("--shadow-alpha", type=float)
    ap.add_argument("--cell", help="WxH in pixels, instead of asking the terminal")
    ap.add_argument("--cols", type=int, default=80, help="window width in columns, with --cell")
    ap.add_argument("--cache", default=os.path.join(
        os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"), "foxbox"))
    ap.add_argument("--png", metavar="DIR", help="also write the images as PNG files")
    ap.add_argument("--id-offset", type=lambda v: int(v, 0), default=0,
                    help="added to every image id, for a second user in the same terminal (foxline in Neovim)")
    ap.add_argument("--probe", action="store_true", help="print the terminal size and exit")
    ap.add_argument("--tty", default="/dev/tty",
                    help="the terminal to ask, for a caller with no terminal of its own (the Neovim server)")
    args = ap.parse_args()

    if args.cell:
        cw, ch = (int(v) for v in args.cell.lower().split("x"))
        cols = args.cols
    else:
        size = terminal_size(args.tty)
        if size is None:
            print("foxbox: the terminal does not report its size in pixels", file=sys.stderr)
            return 2
        cols, rows, cw, ch = size
        if args.probe:
            print(cols, rows, cw, ch)
            return 0

    colors = dict(VARIANTS[args.variant])
    for key in ("paper", "border", "shadow", "shadow_alpha"):
        if getattr(args, key) is not None:
            colors[key] = getattr(args, key)
    try:
        for key in ("paper", "border", "shadow"):
            rgb(colors[key])
    except ValueError as e:
        print(f"foxbox: {e}", file=sys.stderr)
        return 1

    # the colors and the drawing are part of the keys: a change gives new images, not a stale cache
    tag = hashlib.sha1(repr((DRAWING, sorted(colors.items()))).encode()).hexdigest()[:8]
    base_key = f"{args.variant}-{cw}x{ch}-{tag}" + (f"-o{args.id_offset:x}" if args.id_offset else "")
    mid_key = f"{base_key}-{cols}"
    off = args.id_offset
    left_id, right_id = LEFT_ID + off, RIGHT_ID + off
    mid_id, shadow_id = MID_ID + off + min(cols, 0xFFF), SHADOW_ID + off + min(cols, 0xFFF)
    os.makedirs(args.cache, exist_ok=True)
    base_path = os.path.join(args.cache, base_key + ".base")
    mid_path = os.path.join(args.cache, mid_key + ".mid")

    if args.png or not (os.path.exists(base_path) and os.path.exists(mid_path)):
        left, mid, right, shade = images(cw, ch, cols, colors)
        if not os.path.exists(base_path):
            write_atomic(base_path, transmission(left_id, left) + transmission(right_id, right))
        if not os.path.exists(mid_path):
            write_atomic(mid_path, transmission(mid_id, mid) + transmission(shadow_id, shade))
            # one middle and shadow per window width: keep the 40 most recent
            mids = sorted((os.path.join(args.cache, f) for f in os.listdir(args.cache) if f.endswith(".mid")),
                          key=os.path.getmtime)
            for old in mids[:-40]:
                os.remove(old)
        if args.png:
            os.makedirs(args.png, exist_ok=True)
            for name, image in (("left", left), ("mid", mid), ("right", right), ("shadow", shade)):
                with open(os.path.join(args.png, f"foxbox-{name}.png"), "wb") as f:
                    f.write(png(*image))

    print(base_key, base_path, mid_key, mid_path, mid_id, shadow_id)
    return 0


if __name__ == "__main__":
    sys.exit(main())
