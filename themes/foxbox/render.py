#!/usr/bin/env python3
"""foxbox renderer: the image of the prompt box, sent with the kitty graphics protocol.

The box is a window of the Typst desk slides: a card of light paper with a thin frame, rounded
corners and a soft shadow. The card is one line high; the image is two lines high and as wide as
the window, with room for the shadow at the sides and on the line below. It is drawn at the real
size in pixels, so the terminal never scales it and the corners are round, not oval.

Standard library only: PNG through zlib, smooth edges through supersampling, the blur of the
shadow computed directly.

  render.py [--variant light|dark] [--paper RGB] [--border RGB] [--shadow RGB] [--shadow-alpha A]
            [--cell WxH --cols N] [--png FILE] [--probe]

Prints "key file image-id": the file holds the transmission, to be sent as it is. --probe prints
"cols rows cell-width cell-height" and exits. --png also writes the image as a PNG file, for a look
at it; with --cell and --cols it needs no terminal. Exit status 3: the terminal does not report its
size in pixels.
"""
import argparse
import base64
import fcntl
import hashlib
import math
import os
import struct
import sys
import termios
import zlib

# Foxberry: the box is paper, a shade lighter than the terminal background; the frame is the gray of
# the window dots
VARIANTS = {
    "light": {"paper": "F3F5F9", "border": "BCC4D1", "shadow": "000000", "shadow_alpha": 0.155},
    "dark": {"paper": "3B4252", "border": "4C566A", "shadow": "000000", "shadow_alpha": 0.36},
}
# The window of the desk slides (desk-radius in typst/core.typ, desk-shadow in typst/foxberry.typ),
# in points of a slide, where the text is 20.4 pt. A blur of 8 pt is a Gaussian with a deviation of
# half as much. The shadow is moved down and pulled in, most at the top: the light comes from above.
RADIUS, SIGMA, DOWN, PULL_TOP, PULL_SIDE = 8, 4, 3, 1.5, .5
POINT = .035     # one such point as a share of the cell height, for text of the same size
SUPERSAMPLE = 4  # samples per pixel along each axis
IMAGE_ID = 0x0F000000  # + 24 bits of the key
# part of the cache key: raise it whenever the drawing changes, or old images stay in the cache
DRAWING = 6
KEEP = 40        # images in the cache, one per window width


def rgb(hex_color):
    h = hex_color.lstrip("#")
    if len(h) != 6:
        raise ValueError(f"not a color: {hex_color!r} (use RRGGBB)")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


# ── Drawing ──────────────────────────────────────────────────────────────────

def inset_at(y, top, bottom, radius):
    """how far the rounded left edge of a card has moved in at the height y; None outside it"""
    if y < top or y > bottom:
        return None
    d = max(top + radius - y, y - (bottom - radius), 0)
    return radius - math.sqrt(max(radius * radius - d * d, 0))


def left_end(width, cw, ch, colors):
    """the left end of the image, 2 lines high, as rows of (r, g, b, a); its last column is the
    middle of the box. The card starts one cell in."""
    paper, border, shadow = (rgb(colors[k]) for k in ("paper", "border", "shadow"))
    pt = POINT * ch
    radius = max(2, min(RADIUS * pt, ch / 2))
    sigma = max(SIGMA * pt, .5)

    # the shadow: a rounded card, blurred. Along x the blur of an edge is the normal distribution;
    # along y it is summed over the rows of the card
    s_top, s_bottom, s_left = (PULL_TOP + DOWN) * pt, ch + DOWN * pt, cw + PULL_SIDE * pt
    edges = [(y + .5, inset_at(y + .5, s_top, s_bottom, radius)) for y in range(2 * ch)]
    edges = [(y, s_left + i) for y, i in edges if i is not None]

    def blurred(x, weights):
        return sum(w * .5 * (1 + math.erf((x - e) / (sigma * math.sqrt(2)))) for w, e in weights)

    n = SUPERSAMPLE
    rows = []
    for py in range(2 * ch):
        weights = [(math.exp(-((py + .5 - y) / sigma) ** 2 / 2) / (sigma * math.sqrt(2 * math.pi)), e)
                   for y, e in edges]
        weights = [(w, e) for w, e in weights if w > 1e-5]
        fade = min(1, (2 * ch - py - .5) / (.15 * ch))  # nothing is cut at the end of the image
        row = []
        for px in range(width):
            alpha = colors["shadow_alpha"] * blurred(px + .5, weights) * fade
            inside = framed = 0
            if py < ch and px >= cw:
                for i in range(n * n):
                    x, y = px + (i % n + .5) / n, py + (i // n + .5) / n
                    e = inset_at(y, 0, ch, radius)
                    if x < cw + e:
                        continue
                    inside += 1
                    e = inset_at(y, 1, ch - 1, radius - 1)
                    framed += e is None or x < cw + 1 + e
            k = inside / (n * n)            # the card covers this much of the pixel
            out = k + (1 - k) * alpha
            if out < 1 / 510:
                row.append((0, 0, 0, 0))
                continue
            f = framed / inside if inside else 0
            card = [paper[c] + (border[c] - paper[c]) * f for c in range(3)]
            row.append(tuple(round((card[c] * k + shadow[c] * (1 - k) * alpha) / out) for c in range(3))
                       + (round(255 * out),))
        rows.append(row)
    return rows


def picture(cw, ch, cols, colors):
    """the whole image as a PNG. The light comes from above, so the right end mirrors the left"""
    pt = POINT * ch
    width = cols * cw
    end = min(math.ceil(cw + (RADIUS + PULL_SIDE + 3 * SIGMA) * pt) + 1, width // 2)
    raw = []
    for row in left_end(end, cw, ch, colors):
        raw.append(b"\0" + b"".join(map(bytes, row)) + bytes(row[-1]) * (width - 2 * end)
                   + b"".join(map(bytes, reversed(row))))

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, 2 * ch, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(b"".join(raw), 9)) + chunk(b"IEND", b""))


# ── Terminal ─────────────────────────────────────────────────────────────────

def terminal_size(path):
    """(cols, rows, cell width, cell height) from TIOCGWINSZ, or None without pixel sizes"""
    try:
        with open(path) as tty:
            rows, cols, xp, yp = struct.unpack("HHHH", fcntl.ioctl(tty, termios.TIOCGWINSZ, b"\0" * 8))
    except OSError:
        return None
    if not (rows and cols and xp and yp):
        return None
    return cols, rows, xp // cols, yp // rows


def transmission(image_id, data):
    """kitty graphics: transmit a PNG (a=t, no placement), in chunks of 4096, quietly (q=2)"""
    data = base64.b64encode(data).decode()
    out = []
    for k in range(0, len(data), 4096):
        more = int(k + 4096 < len(data))
        head = f"a=t,f=100,i={image_id},q=2,m={more}" if k == 0 else f"m={more}"
        out.append(f"\033_G{head};{data[k:k + 4096]}\033\\")
    return "".join(out)


# ── Main ─────────────────────────────────────────────────────────────────────

def main():
    ap = argparse.ArgumentParser(description="foxbox: the image of the prompt box")
    ap.add_argument("--variant", choices=VARIANTS, default="light")
    ap.add_argument("--paper")
    ap.add_argument("--border")
    ap.add_argument("--shadow")
    ap.add_argument("--shadow-alpha", type=float)
    ap.add_argument("--cell", help="WxH in pixels, instead of asking the terminal")
    ap.add_argument("--cols", type=int, default=80, help="window width in columns, with --cell")
    ap.add_argument("--cache", default=os.path.join(
        os.environ.get("XDG_CACHE_HOME") or os.path.expanduser("~/.cache"), "foxbox"))
    ap.add_argument("--png", metavar="FILE", help="also write the image as a PNG file")
    ap.add_argument("--probe", action="store_true", help="print the terminal size and exit")
    ap.add_argument("--tty", default="/dev/tty", help="the terminal to ask")
    args = ap.parse_args()

    if args.cell:
        cw, ch = (int(v) for v in args.cell.lower().split("x"))
        cols = args.cols
    else:
        size = terminal_size(args.tty)
        if size is None:
            print("foxbox: the terminal does not report its size in pixels", file=sys.stderr)
            return 3
        cols, rows, cw, ch = size
        if args.probe:
            print(cols, rows, cw, ch)
            return 0

    colors = dict(VARIANTS[args.variant])
    for key in colors:
        if getattr(args, key) is not None:
            colors[key] = getattr(args, key)
    try:
        for key in ("paper", "border", "shadow"):
            rgb(colors[key])
    except ValueError as e:
        print(f"foxbox: {e}", file=sys.stderr)
        return 1

    # The id comes from the key: sending an image under an id the terminal already holds deletes all
    # its placements, so another width, variant or cell size must not reuse one that earlier prompts
    # still show
    look = hashlib.sha1(repr((DRAWING, sorted(colors.items()))).encode()).hexdigest()[:8]
    key = f"{args.variant}-{cw}x{ch}-{look}-{cols}"
    image_id = IMAGE_ID | int(hashlib.sha1(key.encode()).hexdigest()[:6], 16)
    os.makedirs(args.cache, exist_ok=True)
    path = os.path.join(args.cache, key + ".box")
    if args.png or not os.path.exists(path):
        image = picture(cw, ch, cols, colors)
        with open(path + ".tmp", "w") as f:
            f.write(transmission(image_id, image))
        os.replace(path + ".tmp", path)
        boxes = sorted((os.path.join(args.cache, f) for f in os.listdir(args.cache) if f.endswith(".box")),
                       key=os.path.getmtime)
        for old in boxes[:-KEEP]:
            os.remove(old)
        if args.png:
            with open(args.png, "wb") as f:
                f.write(image)

    print(key, path, image_id)
    return 0


if __name__ == "__main__":
    sys.exit(main())
