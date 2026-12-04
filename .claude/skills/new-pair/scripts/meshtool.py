#!/usr/bin/env python3
"""Mesh helpers for the decoration heads, Python stdlib only (no numpy on this machine).

    meshtool.py glb2stl in.glb out.stl         TRELLIS GLB to binary STL in the glTF frame
    meshtool.py check mesh.stl                 triangles, edge use (closed: every edge used twice), box
    meshtool.py symfit src.stl                 mirror fit of the head: yaw, roll, plane x
    meshtool.py profile src.stl                side profile: z range and half width per 0.025 of y
    meshtool.py overhang part.stl [--deco]     overhang area in print orientation
    meshtool.py sections mesh.stl AXIS C1,C2   plane sections: small loops with box and mean width

src.stl is a TRELLIS bust in the glTF frame (+Y up, face +Z). symfit and profile first turn it
into the cut_head frame (head towards -Y, +Z up), as src_turn=[90,0,0] does in `make heads`.
Reads binary or ASCII STL. Run with python3 -I when the input came from the internet.
"""
import collections
import json
import math
import re
import struct
import sys


def read_stl(path):
    d = open(path, 'rb').read()
    if len(d) >= 84 and 84 + 50 * struct.unpack_from('<I', d, 80)[0] == len(d):
        n = struct.unpack_from('<I', d, 80)[0]
        return [tuple(tuple(v[3 * k:3 * k + 3]) for k in range(3))
                for v in (struct.unpack_from('<9f', d, 84 + 50 * i + 12) for i in range(n))]
    v = [tuple(float(x) for x in m.groups()) for m in re.finditer(rb'vertex\s+(\S+)\s+(\S+)\s+(\S+)', d)]
    return [tuple(v[i:i + 3]) for i in range(0, len(v), 3)]


def write_stl(path, tris, header=b'meshtool'):
    with open(path, 'wb') as f:
        f.write(header.ljust(80, b' ')[:80])
        f.write(struct.pack('<I', len(tris)))
        for a, b, c in tris:
            u = [b[i] - a[i] for i in range(3)]
            v = [c[i] - a[i] for i in range(3)]
            n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
            l = math.sqrt(sum(x * x for x in n)) or 1
            f.write(struct.pack('<12fH', *[x / l for x in n], *a, *b, *c, 0))


def edge_use(tris):
    vid = {}
    faces = [tuple(vid.setdefault(p, len(vid)) for p in t) for t in tris]
    ec = collections.Counter()
    for f in faces:
        for a, b in ((f[0], f[1]), (f[1], f[2]), (f[2], f[0])):
            ec[(min(a, b), max(a, b))] += 1
    return faces, vid, ec


def cmd_check(path):
    tris = read_stl(path)
    faces, vid, ec = edge_use(tris)
    uses = collections.Counter(ec.values())
    print('triangles', len(tris), 'vertices', len(vid))
    print('edge use', dict(uses), '(closed)' if set(uses) == {2} else '(NOT closed: repair before OpenSCAD)')
    pts = list(vid)
    lo = [min(p[k] for p in pts) for k in range(3)]
    hi = [max(p[k] for p in pts) for k in range(3)]
    print('box min', ['%.4g' % x for x in lo], 'max', ['%.4g' % x for x in hi],
          'size', ['%.4g' % (h - l) for h, l in zip(hi, lo)])


def cmd_glb2stl(src, dst):
    d = open(src, 'rb').read()
    jlen = struct.unpack_from('<I', d, 12)[0]
    j = json.loads(d[20:20 + jlen])
    base = 20 + jlen + 8
    if any(n.get('matrix') or n.get('rotation') or n.get('translation') or n.get('scale') for n in j.get('nodes', [])):
        sys.exit('GLB has node transforms; this converter ignores them')

    def accessor(i):
        a = j['accessors'][i]
        bv = j['bufferViews'][a['bufferView']]
        n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3}[a['type']]
        fmt = {5126: 'f', 5125: 'I', 5123: 'H', 5121: 'B'}[a['componentType']]
        stride = bv.get('byteStride', n * struct.calcsize(fmt))
        off = base + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        return [struct.unpack_from('<' + fmt * n, d, off + k * stride) for k in range(a['count'])]

    tris = []
    for m in j['meshes']:
        for p in m['primitives']:
            if p.get('mode', 4) != 4:
                sys.exit('primitive is not a triangle list')
            pos = accessor(p['attributes']['POSITION'])
            idx = [t[0] for t in accessor(p['indices'])]
            tris += [(pos[idx[k]], pos[idx[k + 1]], pos[idx[k + 2]]) for k in range(0, len(idx), 3)]
    # A vertex that only one triangle uses cannot be part of a closed surface: such a triangle is
    # a stray fin (the rhino GLB had one, which also gave an edge used 3 times).
    while True:
        faces, vid, ec = edge_use(tris)
        vuse = collections.Counter(v for f in faces for v in f)
        stray = [i for i, f in enumerate(faces) if any(vuse[v] == 1 for v in f)]
        if not stray:
            break
        print('dropped stray triangles', stray)
        tris = [t for i, t in enumerate(tris) if i not in set(stray)]
    write_stl(dst, tris, b'TRELLIS GLB to STL, glTF frame')
    cmd_check(dst)


def to_cut_frame(tris):
    return list({(x, -z, y) for t in tris for (x, y, z) in t})


def cmd_symfit(path):
    pts = to_cut_frame(read_stl(path))
    ys = [p[1] for p in pts]
    # The head is the front part of the bust; the neck behind it is often not symmetric.
    head = [p for p in pts if p[1] < min(ys) + 0.65 * (max(ys) - min(ys))]
    cell = 0.02 * (max(ys) - min(ys))

    def turned(yaw, roll):
        out = []
        for x, y, z in head:
            c, s = math.cos(yaw), math.sin(yaw)
            x, y = c * x - s * y, s * x + c * y
            c, s = math.cos(roll), math.sin(roll)
            x, z = c * x + s * z, -s * x + c * z
            out.append((x, y, z))
        return out

    def score(r, x0):
        g = collections.defaultdict(list)
        for q in r:
            g[tuple(int(math.floor(v / cell)) for v in q)].append(q)
        tot = 0
        for q in r[::3]:
            m = (2 * x0 - q[0], q[1], q[2])
            k = tuple(int(math.floor(v / cell)) for v in m)
            best = cell * cell
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    for dz in (-1, 0, 1):
                        for o in g.get((k[0] + dx, k[1] + dy, k[2] + dz), ()):
                            best = min(best, sum((o[i] - m[i]) ** 2 for i in range(3)))
            tot += best
        return math.sqrt(tot / len(r[::3]))

    best = None
    for yaw in [0.5 * i for i in range(-8, 9)]:
        for roll in [0.5 * i for i in range(-8, 9)]:
            r = turned(math.radians(yaw), math.radians(roll))
            x0 = sum(q[0] for q in r) / len(r)
            s = score(r, x0)
            if best is None or s < best[0]:
                best = (s, yaw, roll, x0)
    s, yaw, roll, x0 = best
    r = turned(math.radians(yaw), math.radians(roll))
    x0 = min((x0 + d * cell / 10 for d in range(-10, 11)), key=lambda x: score(r, x))
    print('best yaw %.1f deg, roll %.1f deg (about +Z and +Y of the cut frame), plane x = %.4f, rms %.4g'
          % (yaw, roll, x0, score(r, x0)))
    print('no turn rms %.4g' % score(turned(0, 0), x0))


def cmd_profile(path):
    pts = to_cut_frame(read_stl(path))
    b = 0.025 * (max(p[1] for p in pts) - min(p[1] for p in pts))
    prof = collections.defaultdict(lambda: [1e9, -1e9, 0])
    for x, y, z in pts:
        e = prof[round(y / b)]
        e[0], e[1], e[2] = min(e[0], z), max(e[1], z), max(e[2], abs(x))
    print('cut frame: head towards -y, +z up')
    print('     y    zmin    zmax  half-w')
    for k in sorted(prof):
        print('%6.3f %7.3f %7.3f %7.3f' % (k * b, *prof[k]))
    for name, key in (('top', lambda p: p[2]), ('front', lambda p: -p[1]), ('bottom', lambda p: -p[2])):
        print(name, ['%.4f' % v for v in max(pts, key=key)])


def cmd_overhang(path, deco):
    tris = read_stl(path)
    if deco:
        tris = [tuple((p[0], -p[2], p[1]) for p in t) for t in tris]
    zmin = min(p[2] for t in tris for p in t)
    total = 0
    cells = collections.defaultdict(float)
    for a, b, c in tris:
        u = [b[i] - a[i] for i in range(3)]
        v = [c[i] - a[i] for i in range(3)]
        n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
        l = math.sqrt(sum(x * x for x in n))
        zc = (a[2] + b[2] + c[2]) / 3
        if l and n[2] / l < -0.72 and zc > zmin + 0.2:
            total += l / 2
            xc, yc = (a[0] + b[0] + c[0]) / 3, (a[1] + b[1] + c[1]) / 3
            cells[(round(xc / 3) * 3, round(yc / 3) * 3, round(zc / 2) * 2)] += l / 2
    print('overhang %.1f mm2 (facet normal z < -0.72, bed layer ignored; the mount bridge is about 106)' % total)
    print('print frame: z up from the bed (= deco +y), y = deco -z')
    for k, v in sorted(cells.items(), key=lambda t: -t[1])[:14]:
        print('  x %4d  y %4d  z %4d : %.1f' % (*k, v))


def cmd_sections(path, axis, values, max_area=30):
    tris = read_stl(path)
    ax = 'xyz'.index(axis)
    u, v = [k for k in range(3) if k != ax]

    def key(p):
        return (round(p[0], 4), round(p[1], 4))

    for c in values:
        segs = []
        for t in tris:
            dist = [p[ax] - c for p in t]
            q = []
            for i in range(3):
                a, b = t[i], t[(i + 1) % 3]
                da, db = dist[i], dist[(i + 1) % 3]
                if (da < 0) != (db < 0):
                    s = da / (da - db)
                    q.append((a[u] + s * (b[u] - a[u]), a[v] + s * (b[v] - a[v])))
            if len(q) == 2:
                segs.append(q)
        ends = collections.defaultdict(list)
        for i, (a, b) in enumerate(segs):
            ends[key(a)].append(i)
            ends[key(b)].append(i)
        used = [False] * len(segs)
        loops = []
        for i in range(len(segs)):
            if used[i]:
                continue
            used[i] = True
            loop, cur = [segs[i][0], segs[i][1]], segs[i][1]
            while True:
                nxt = [k for k in ends[key(cur)] if not used[k]]
                if not nxt:
                    break
                used[nxt[0]] = True
                a, b = segs[nxt[0]]
                cur = b if key(a) == key(cur) else a
                loop.append(cur)
            loops.append(loop)
        print('%s = %g: %d loops' % (axis, c, len(loops)))
        for L in loops:
            area = abs(sum(L[i][0] * L[i + 1][1] - L[i + 1][0] * L[i][1] for i in range(len(L) - 1))) / 2
            per = sum(math.dist(L[i], L[i + 1]) for i in range(len(L) - 1))
            if area < max_area:
                us, vs = [p[0] for p in L], [p[1] for p in L]
                print('   %s %.2f..%.2f  %s %.2f..%.2f  area %.2f  mean width %.2f'
                      % ('xyz'[u], min(us), max(us), 'xyz'[v], min(vs), max(vs), area, 2 * area / per if per else 0))


def main(a):
    if len(a) >= 3 and a[0] == 'glb2stl':
        cmd_glb2stl(a[1], a[2])
    elif len(a) == 2 and a[0] == 'check':
        cmd_check(a[1])
    elif len(a) == 2 and a[0] == 'symfit':
        cmd_symfit(a[1])
    elif len(a) == 2 and a[0] == 'profile':
        cmd_profile(a[1])
    elif len(a) >= 2 and a[0] == 'overhang':
        cmd_overhang(a[1], '--deco' in a)
    elif len(a) == 4 and a[0] == 'sections':
        cmd_sections(a[1], a[2], [float(x) for x in a[3].split(',')])
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main(sys.argv[1:])
