#!/usr/bin/env python3
"""Extract PCB geometry from a KiCad .kicad_pcb file into an OpenSCAD include.

Usage: kicad2scad.py <board.kicad_pcb> <prefix> <out.scad>

Writes the board outline (Edge.Cuts), mounting holes (MOUNT-HOLE* footprints)
and every part's position, rotation and footprint box. KiCad's Y points down;
it is flipped so +Y is up, then the outline's lower-left corner is moved to [0, 0].
"""
import math
import os
import re
import sys

# tPlace, tKeepout and tDocu after the Eagle import.
FOOTPRINT_LAYERS = {"F.SilkS", "F.CrtYd", "F.Fab", "B.SilkS", "B.CrtYd", "B.Fab"}

TOKEN = re.compile(r'\(|\)|"(?:[^"\\]|\\.)*"|[^\s()]+')


def parse_sexpr(text):
    stack = [[]]
    for tok in TOKEN.findall(text):
        if tok == "(":
            stack.append([])
        elif tok == ")":
            node = stack.pop()
            stack[-1].append(node)
        elif tok.startswith('"'):
            stack[-1].append(tok[1:-1].replace('\\"', '"').replace("\\\\", "\\"))
        else:
            stack[-1].append(tok)
    return stack[0][0]


def children(node, tag):
    return [c for c in node if isinstance(c, list) and c and c[0] == tag]


def child(node, tag):
    found = children(node, tag)
    return found[0] if found else None


def xy(node, tag):
    c = child(node, tag)
    return float(c[1]), float(c[2])


def layer(node):
    c = child(node, "layer")
    return c[1] if c else None


def prop(fp, name):
    for p in children(fp, "property"):
        if p[1] == name:
            return p[2]
    return ""


def stroke_r(node):
    s = child(node, "stroke")
    w = child(s, "width") if s else child(node, "width")
    return float(w[1]) / 2 if w else 0.0


def pad_points(pad, fp_angle):
    at = child(pad, "at")
    x, y = float(at[1]), -float(at[2])
    sx, sy = xy(pad, "size")
    if pad[3] == "circle":
        return [(x, y, sx / 2)]
    # The file stores the pad angle with the footprint angle already added.
    a = math.radians((float(at[3]) if len(at) > 3 else 0.0) - fp_angle)
    c, s = math.cos(a), math.sin(a)
    return [(x + dx * c - dy * s, y + dx * s + dy * c, 0)
            for dx in (-sx / 2, sx / 2) for dy in (-sy / 2, sy / 2)]


def footprint_points(fp, fp_angle):
    """Points (with radius) that bound a footprint, in its own Y-up coordinates."""
    pts = []
    for el in fp:
        if not isinstance(el, list) or not el:
            continue
        tag = el[0]
        if tag == "pad":
            pts += pad_points(el, fp_angle)
        elif layer(el) not in FOOTPRINT_LAYERS:
            continue
        elif tag in ("fp_line", "fp_arc", "fp_rect"):
            r = stroke_r(el)
            pts += [(x, -y, r) for x, y in (xy(el, "start"), xy(el, "end"))]
        elif tag == "fp_circle":
            (cx, cy), (ex, ey) = xy(el, "center"), xy(el, "end")
            pts.append((cx, -cy, math.hypot(ex - cx, ey - cy) + stroke_r(el)))
        elif tag == "fp_poly":
            pts += [(float(p[1]), -float(p[2]), 0) for p in children(child(el, "pts"), "xy")]
    return pts


def footprint_box(fp, x, y, angle):
    a = math.radians(angle)
    c, s = math.cos(a), math.sin(a)
    xs, ys = [], []
    for px, py, r in footprint_points(fp, angle):
        bx, by = x + px * c - py * s, y + px * s + py * c
        xs += [bx - r, bx + r]
        ys += [by - r, by + r]
    if not xs:
        return [x, y, x, y]
    return [min(xs), min(ys), max(xs), max(ys)]


def edge_segments(board):
    segs = []
    for el in board:
        if not isinstance(el, list) or not el or layer(el) != "Edge.Cuts":
            continue
        tag = el[0]
        if tag in ("gr_line", "gr_arc"):
            if tag == "gr_arc":
                print("warning: outline has arcs; only their end points are used", file=sys.stderr)
            segs.append((xy(el, "start"), xy(el, "end")))
        elif tag == "gr_rect":
            (x0, y0), (x1, y1) = xy(el, "start"), xy(el, "end")
            corners = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
            segs += list(zip(corners, corners[1:] + corners[:1]))
        else:
            sys.exit(f"unsupported outline item on Edge.Cuts: {tag}")
    return [((ax, -ay), (bx, -by)) for (ax, ay), (bx, by) in segs]


def chain_outline(segments):
    """Order loose Edge.Cuts segments into one closed polygon."""
    segs = list(segments)
    poly = [segs[0][0], segs[0][1]]
    segs.pop(0)
    close = lambda p, q: abs(p[0] - q[0]) < 1e-3 and abs(p[1] - q[1]) < 1e-3
    while segs:
        for i, (a, b) in enumerate(segs):
            if close(a, poly[-1]):
                poly.append(b)
            elif close(b, poly[-1]):
                poly.append(a)
            else:
                continue
            segs.pop(i)
            break
        else:
            sys.exit("board outline on Edge.Cuts is not one closed loop")
    if close(poly[0], poly[-1]):
        poly.pop()
    start = min(range(len(poly)), key=lambda i: poly[i][0] + poly[i][1])
    return poly[start:] + poly[:start]


def fmt(v):
    return f"{round(v, 3) + 0.0:g}"


def main(pcb, prefix, out):
    with open(pcb) as f:
        board = parse_sexpr(f.read())

    outline = chain_outline(edge_segments(board))
    ox = min(p[0] for p in outline)
    oy = min(p[1] for p in outline)
    sx = max(p[0] for p in outline) - ox
    sy = max(p[1] for p in outline) - oy

    holes, parts = [], []
    for fp in children(board, "footprint"):
        at = child(fp, "at")
        x, y = float(at[1]), -float(at[2])
        angle = float(at[3]) % 360 if len(at) > 3 else 0.0
        mirror = layer(fp) == "B.Cu"
        name = prop(fp, "Reference")
        package = fp[1].split(":", 1)[-1]
        value = prop(fp, "Value")
        if value.startswith("MOUNT-HOLE"):
            drill = max(float(child(p, "drill")[1]) for p in children(fp, "pad"))
            holes.append((name, x - ox, y - oy, drill))
            continue
        x0, y0, x1, y1 = footprint_box(fp, x, y, angle)
        parts.append((name, package, value, x - ox, y - oy,
                      angle, mirror, [x0 - ox, y0 - oy, x1 - ox, y1 - oy]))

    src = os.path.relpath(pcb, os.path.join(os.path.dirname(__file__), "..", ".."))
    lines = [
        f"// Generated by shield/tools/kicad2scad.py from {src}. Do not edit; run `make pcb`.",
        "// Units mm. Origin = lower-left corner of the board outline. +Y = KiCad -Y.",
        "",
        f"{prefix}_size = [{fmt(sx)}, {fmt(sy)}];",
        f"{prefix}_outline = [{', '.join(f'[{fmt(px - ox)}, {fmt(py - oy)}]' for px, py in outline)}];",
        "",
        "// [name, x, y, drill]",
        f"{prefix}_holes = [",
        *[f'  ["{n}", {fmt(hx)}, {fmt(hy)}, {fmt(d)}],' for n, hx, hy, d in sorted(holes)],
        "];",
        "",
        "// [name, package, value, x, y, rot, mirrored, [x0, y0, x1, y1] footprint box]",
        f"{prefix}_parts = [",
        *[
            f'  ["{n}", "{p}", "{v}", {fmt(px)}, {fmt(py)}, {fmt(a)}, {str(m).lower()}, '
            f"[{', '.join(fmt(b) for b in box)}]],"
            for n, p, v, px, py, a, m, box in sorted(parts)
        ],
        "];",
        "",
    ]
    with open(out, "w") as f:
        f.write("\n".join(lines))


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
