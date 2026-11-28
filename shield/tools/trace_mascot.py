#!/usr/bin/env python3
"""Trace a black-on-white mascot picture into an OpenSCAD polygon for lib/controller_mascots.scad.

The picture is mirrored onto itself (left and right halves averaged), scaled to height_mm, cleaned so
that no engraved line is thinner than min_black and no gap thinner than min_white (the nozzle cannot
make them), traced and written as <name>_trace_points / <name>_trace_paths in mm, centred on [0, 0].
Needs only Pillow.

    python3 tools/trace_mascot.py picture.png lib/tiger_trace.scad tiger
"""
import argparse

from PIL import Image, ImageChops, ImageFilter


def symmetry_axis(im):
    w, h = im.size
    px = im.load()
    cols = [sum(255 - px[x, y] for y in range(0, h, 2)) for x in range(w)]
    ink = [x for x in range(w) if cols[x] > 0]
    lo, hi = ink[0], ink[-1]
    best = None
    for twice_c in range(2 * lo + (hi - lo) // 2, 2 * hi - (hi - lo) // 2):
        err = 0
        for x in range(lo, hi + 1):
            m = twice_c - x
            err += abs(cols[x] - (cols[m] if 0 <= m < w else 0))
        if best is None or err < best[0]:
            best = (err, twice_c)
    return best[1] / 2


def mirrored(im, axis):
    """Average of the picture and its mirror about x = axis, cropped symmetric around the axis."""
    w, h = im.size
    half = int(min(axis, w - 1 - axis))
    left = im.crop((int(round(axis - half)), 0, int(round(axis - half)) + 2 * half + 1, h))
    return Image.blend(left, left.transpose(Image.FLIP_LEFT_RIGHT), 0.5)


def ink_box(bw):
    """Bounding box of black (0) pixels."""
    return bw.point(lambda v: 255 if v < 128 else 0).getbbox()


def odd(n):
    n = max(1, int(round(n)))
    return n if n % 2 else n + 1


def disc_filter(bw, r, op):
    """Min (op = ImageChops.darker, grows black) or max (ImageChops.lighter) over a disc of radius r px.
    ImageChops.offset wraps around, so the picture needs a white border wider than r."""
    out = bw
    ri = int(r)
    for dx in range(-ri, ri + 1):
        for dy in range(-ri, ri + 1):
            if (dx or dy) and dx * dx + dy * dy <= r * r:
                out = op(out, ImageChops.offset(bw, dx, dy))
    return out


def grow_black(bw, r):
    return disc_filter(bw, r, ImageChops.darker) if r > 0 else bw


def shrink_black(bw, r):
    return disc_filter(bw, r, ImageChops.lighter) if r > 0 else bw


def clean(bw, px_mm, thin, min_white, min_black, smooth):
    """thin: shrink the black lines by this per side (mm), which widens the gaps between them. Then
    gaps narrower than min_white are closed and lines narrower than min_black dropped."""
    bw = shrink_black(bw, thin * px_mm)
    r = min_white * px_mm / 2
    bw = shrink_black(grow_black(bw, r), r)
    r = min_black * px_mm / 2
    bw = grow_black(shrink_black(bw, r), r)
    if smooth > 0:
        bw = bw.filter(ImageFilter.GaussianBlur(smooth * px_mm)).point(lambda v: 0 if v < 128 else 255)
    return bw


def contours(bw):
    """Marching squares on black pixels: closed loops of edge points, black on the left."""
    w, h = bw.size
    px = bw.load()

    def ink(x, y):
        return 0 <= x < w and 0 <= y < h and px[x, y] < 128

    # Directed edges between pixel corners with black on one side; joined into loops.
    nxt = {}
    for y in range(-1, h):
        for x in range(-1, w):
            a, b = ink(x, y), ink(x + 1, y)
            if a != b:  # vertical edge between (x, y) and (x + 1, y)
                p, q = (x + 1, y), (x + 1, y + 1)
                nxt.setdefault(*(p, q) if a else (q, p))
            a, b = ink(x, y), ink(x, y + 1)
            if a != b:  # horizontal edge between (x, y) and (x, y + 1)
                p, q = (x, y + 1), (x + 1, y + 1)
                nxt.setdefault(*(q, p) if a else (p, q))
    loops = []
    seen = set()
    for start in nxt:
        if start in seen:
            continue
        loop, p = [], start
        while p not in seen:
            seen.add(p)
            loop.append(p)
            p = nxt[p]
        loops.append(loop)
    return loops


def simplify(pts, tol):
    """Douglas-Peucker on a closed loop."""
    def rdp(seg):
        if len(seg) < 3:
            return seg
        (x0, y0), (x1, y1) = seg[0], seg[-1]
        dx, dy = x1 - x0, y1 - y0
        n = (dx * dx + dy * dy) ** 0.5 or 1e-9
        i, dmax = 0, -1
        for j in range(1, len(seg) - 1):
            d = abs(dy * (seg[j][0] - x0) - dx * (seg[j][1] - y0)) / n
            if d > dmax:
                i, dmax = j, d
        if dmax <= tol:
            return [seg[0], seg[-1]]
        return rdp(seg[: i + 1])[:-1] + rdp(seg[i:])

    far = max(range(len(pts)), key=lambda j: (pts[j][0] - pts[0][0]) ** 2 + (pts[j][1] - pts[0][1]) ** 2)
    a = rdp(pts[: far + 1])
    b = rdp(pts[far:] + [pts[0]])
    return a[:-1] + b[:-1]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("out")
    ap.add_argument("name")
    ap.add_argument("--height", type=float, default=20.4, help="drawing height, mm")
    ap.add_argument("--px-mm", type=float, default=40, help="working resolution")
    ap.add_argument("--thin", type=float, default=0.03, help="shrink the black lines by this, mm per side")
    ap.add_argument("--min-white", type=float, default=0.2)
    ap.add_argument("--min-black", type=float, default=0.15)
    ap.add_argument("--smooth", type=float, default=0.03, help="blur before the final threshold, mm")
    ap.add_argument("--tol", type=float, default=0.03, help="outline simplification, mm")
    ap.add_argument("--preview", help="also save the cleaned bitmap here")
    a = ap.parse_args()

    im = Image.open(a.src).convert("L")
    im = mirrored(im, symmetry_axis(im))
    box = ink_box(im)
    im = im.crop(box)
    scale = a.height * a.px_mm / im.size[1]
    pad = int(a.px_mm)
    big = im.resize((odd(im.size[0] * scale), round(im.size[1] * scale)), Image.LANCZOS)
    canvas = Image.new("L", (big.size[0] + 2 * pad, big.size[1] + 2 * pad), 255)
    canvas.paste(big, (pad, pad))
    bw = canvas.point(lambda v: 0 if v < 128 else 255)
    bw = clean(bw, a.px_mm, a.thin, a.min_white, a.min_black, a.smooth)
    # Cleaning mirrors exactly only if the bitmap does; force it.
    bw = Image.blend(bw, bw.transpose(Image.FLIP_LEFT_RIGHT), 0.5).point(lambda v: 0 if v < 128 else 255)
    if a.preview:
        bw.save(a.preview)

    loops = [simplify(l, a.tol * a.px_mm) for l in contours(bw)]
    loops = [l for l in loops if len(l) >= 3]
    cx, cy = bw.size[0] / 2, bw.size[1] / 2
    pts, paths = [], []
    for l in loops:
        paths.append(list(range(len(pts), len(pts) + len(l))))
        pts += [((x - cx) / a.px_mm, (cy - y) / a.px_mm) for x, y in l]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    with open(a.out, "w") as f:
        f.write(f"// Generated by tools/trace_mascot.py from {a.src.split('/')[-1]}; do not edit.\n")
        f.write(f"{a.name}_trace_size = [{max(xs) - min(xs):.2f}, {max(ys) - min(ys):.2f}];\n")
        f.write(f"{a.name}_trace_centre = [{(max(xs) + min(xs)) / 2:.2f}, {(max(ys) + min(ys)) / 2:.2f}];\n")
        f.write(f"{a.name}_trace_points = [" + ",".join(f"[{x:.3f},{y:.3f}]" for x, y in pts) + "];\n")
        f.write(f"{a.name}_trace_paths = [" + ",".join("[" + ",".join(map(str, p)) + "]" for p in paths) + "];\n")
    print(f"{len(loops)} loops, {len(pts)} points, size {max(xs) - min(xs):.2f} x {max(ys) - min(ys):.2f} mm")


if __name__ == "__main__":
    main()
