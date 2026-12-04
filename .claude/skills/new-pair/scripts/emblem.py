#!/usr/bin/env python3
"""Tools for drawing a medallion (controller mascot) after a black-and-white emblem.

    emblem.py frame emblem.png HEIGHT DIR       scale the emblem's black box to HEIGHT mm; writes
                                                DIR/frame.json, DIR/grid.png (1 mm grid) and 4 quarter crops
    emblem.py zoom DIR X0 Y0 X1 Y1 [IMAGE]      crop in mm with a 0.5 mm grid (default IMAGE: the emblem)
    emblem.py overlay DIR DRAWING.scad OUT.png  the drawing in red over the emblem, same mm scale
    emblem.py blobs FILE.svg [MIN_AREA]         connected areas of an OpenSCAD 2D SVG: area and box in mm

Frame: mm, origin at the centre of the emblem's black box, +y up. DRAWING.scad must draw in this
frame (mascot_mark() centres a drawing on its own outline box: shift it back if they differ).
OpenSCAD 2021 SVG has stroke="black" stroke-width="0.5": overlay and blobs remove that stroke,
or every line looks 0.5 mm too wide. Needs Pillow and ImageMagick.
"""
import collections
import json
import os
import re
import subprocess
import sys

from PIL import Image, ImageDraw


def load_frame(d):
    return json.load(open(os.path.join(d, 'frame.json')))


def to_px(f, x, y):
    return (f['cx'] + x * f['s'], f['cy'] - y * f['s'])


def grid(img, f, x0, y0, x1, y1, step, label_every, up):
    a = to_px(f, x0, y1)
    b = to_px(f, x1, y0)
    c = img.crop((int(a[0]), int(a[1]), int(b[0]), int(b[1])))
    c = c.resize((c.width * up, c.height * up))
    d = ImageDraw.Draw(c)
    k = int(x0 / step) - 1
    while k * step <= x1:
        x = (to_px(f, k * step, 0)[0] - int(a[0])) * up
        major = abs(k * step / label_every - round(k * step / label_every)) < 1e-6
        d.line([(x, 0), (x, c.height)], fill=(255, 0, 0) if major else (255, 180, 180))
        if major:
            d.text((x + 2, 2), '%g' % (k * step), fill=(0, 0, 255))
        k += 1
    k = int(y0 / step) - 1
    while k * step <= y1:
        y = (to_px(f, 0, k * step)[1] - int(a[1])) * up
        major = abs(k * step / label_every - round(k * step / label_every)) < 1e-6
        d.line([(0, y), (c.width, y)], fill=(255, 0, 0) if major else (255, 180, 180))
        if major:
            d.text((2, y + 2), '%g' % (k * step), fill=(0, 0, 255))
        k += 1
    return c


def cmd_frame(src, height, d):
    os.makedirs(d, exist_ok=True)
    im = Image.open(src).convert('L')
    p = im.load()
    xs, ys = [], []
    for y in range(im.height):
        for x in range(im.width):
            if p[x, y] < 128:
                xs.append(x)
                ys.append(y)
    f = {'emblem': os.path.abspath(src), 's': (max(ys) - min(ys)) / height,
         'cx': (min(xs) + max(xs)) / 2, 'cy': (min(ys) + max(ys)) / 2}
    json.dump(f, open(os.path.join(d, 'frame.json'), 'w'))
    w, h = (max(xs) - min(xs)) / f['s'] / 2 + 0.5, height / 2 + 0.5
    rgb = Image.open(src).convert('RGB')
    grid(rgb, f, -w, -h, w, h, 1, 5, 2).save(os.path.join(d, 'grid.png'))
    for n, (x0, y0, x1, y1) in {'tl': (-w, 0, 0, h), 'tr': (0, 0, w, h), 'bl': (-w, -h, 0, 0), 'br': (0, -h, w, 0)}.items():
        grid(rgb, f, x0, y0, x1, y1, 1, 1, 2).save(os.path.join(d, 'grid_%s.png' % n))
    print('%.2f px/mm; drawing box %.2f x %.2f mm; written %s/grid*.png' % (f['s'], 2 * w - 1, height, d))


def cmd_zoom(d, x0, y0, x1, y1, image=None):
    f = load_frame(d)
    out = os.path.join(d, 'zoom_%g_%g_%g_%g.png' % (x0, y0, x1, y1))
    grid(Image.open(image or f['emblem']).convert('RGB'), f, x0, y0, x1, y1, 0.5, 1, 4).save(out)
    print(out)


def svg_without_stroke(path):
    s = open(path).read().replace('stroke="black"', 'stroke="none"').replace('fill="lightgray"', 'fill="black"')
    open(path, 'w').write(s)
    return [float(v) for v in re.search(r'viewBox="([^"]*)"', s).group(1).split()]


def cmd_overlay(d, scad, out):
    f = load_frame(d)
    svg = os.path.join(d, 'overlay.svg')
    subprocess.run(['openscad', '-o', svg, scad], check=True, capture_output=True)
    vb = svg_without_stroke(svg)
    png = os.path.join(d, 'overlay_draw.png')
    subprocess.run(['magick', '-density', str(f['s'] * 25.4), '-background', 'none', svg, '-alpha', 'set',
                    '-fill', 'red', '-colorize', '100', '-channel', 'A', '-evaluate', 'multiply', '0.6', '+channel', png], check=True)
    x, y = round(f['cx'] + vb[0] * f['s']), round(f['cy'] + vb[1] * f['s'])
    subprocess.run(['magick', f['emblem'], '-fill', 'white', '-colorize', '45', png,
                    '-geometry', '+%d+%d' % (x, y), '-composite', out], check=True)
    print(out)


def cmd_blobs(svg, min_area=0.03):
    vb = svg_without_stroke(svg)
    png = svg + '.png'
    subprocess.run(['magick', '-density', str(50 * 25.4), '-background', 'white', svg, '-flatten', png], check=True)
    im = Image.open(png).convert('L')
    p = im.load()
    seen = set()
    out = []
    for y in range(im.height):
        for x in range(im.width):
            if p[x, y] < 128 and (x, y) not in seen:
                q = collections.deque([(x, y)])
                seen.add((x, y))
                pts = []
                while q:
                    a, b = q.popleft()
                    pts.append((a, b))
                    for n in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                        if 0 <= n[0] < im.width and 0 <= n[1] < im.height and n not in seen and p[n] < 128:
                            seen.add(n)
                            q.append(n)
                xs = [vb[0] + a / 50 for a, b in pts]
                ys = [-(vb[1] + b / 50) for a, b in pts]
                out.append((len(pts) / 2500, min(xs), max(xs), min(ys), max(ys)))
    for a, x0, x1, y0, y1 in sorted(out, reverse=True):
        if a >= min_area:
            print('area %.3f  x %.2f..%.2f  y %.2f..%.2f  (%.2f x %.2f)' % (a, x0, x1, y0, y1, x1 - x0, y1 - y0))


def main(a):
    if len(a) == 4 and a[0] == 'frame':
        cmd_frame(a[1], float(a[2]), a[3])
    elif len(a) in (6, 7) and a[0] == 'zoom':
        cmd_zoom(a[1], *map(float, a[2:6]), *a[6:])
    elif len(a) == 4 and a[0] == 'overlay':
        cmd_overlay(a[1], a[2], a[3])
    elif len(a) in (2, 3) and a[0] == 'blobs':
        cmd_blobs(a[1], *map(float, a[2:]))
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main(sys.argv[1:])
