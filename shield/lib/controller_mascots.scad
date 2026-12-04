// Mascot line drawings engraved on the controller block top, one per vehicle decoration
// (bull, eagle, shark, tiger).
// 2D, centred on [0, 0], head top to +Y (the block front). mascot_mark(name) draws one,
// mascot_size(name) is its [width, height].

mark_line_w = 0.8;

function bezier(p, t) = pow(1 - t, 3) * p[0] + 3 * pow(1 - t, 2) * t * p[1] + 3 * (1 - t) * t * t * p[2] + pow(t, 3) * p[3];
function bezier_pts(p, n = 12) = [for (i = [0 : n - 1]) bezier(p, i / n)];

// Hull of each pair of neighbouring [x, y, r] circles.
module mascot_chain(pts) for (i = [0 : len(pts) - 2]) hull() {
    translate([pts[i].x, pts[i].y]) circle(pts[i].z);
    translate([pts[i + 1].x, pts[i + 1].y]) circle(pts[i + 1].z);
}

module mascot_outline(w = mark_line_w) difference() {
    children();
    offset(delta = -w) children();
}

// Bull head in the style of a mascot drawing, front view, horns to +Y: outlines for the head
// (wide top, narrow chin) and the nose; horns, ears, brows, eyes, nostrils and ring filled.
// Right half; the jaw outline closes the nose at the bottom.
bull_head = [[5.3, 5], [5.4, 0], [5.1, -3], [4.5, -6.5], [3.3, -9.3], [1.7, -11]];
// Horn centre line: cubic Bezier from the head corner out and up to the point.
bull_horn_path = [[4.6, 3.6], [10.8, 3.0], [12.2, 6.9], [8.0, 9.3]];
bull_horn_r = [1.25, 0.25];
// [x, y, r] chains.
bull_ear = [[5, 0.6, 0.9], [7.2, 0.3, 0.8], [9.6, -0.6, 0.25]];
bull_brow = [[3.3, 1.05, 0.4], [0, -0.5, 0.4]];
bull_eye = [[3, -0.9, 0.35], [1.7, -1.5, 0.55]];
bull_nostril = [[0.9, -4.6, 0.45], [1.3, -5.3, 0.55]];
// Nose outline: hull of these circles and their mirror, cut off by the jaw.
bull_nose = [[1.2, -4.9, 2.3], [1.2, -12, 2.3]];
// [x, y, r, half line width]; hangs through the nostrils.
bull_ring = [0, -7.3, 1.8, 0.3];
bull_x = 12.2 + bull_horn_r[1];
bull_y = [bull_head[len(bull_head) - 1].y, bull_horn_path[3].y + bull_horn_r[1]];

bull_horn = [for (i = [0 : 20]) let(t = i / 20)
    concat(bezier(bull_horn_path, t), bull_horn_r[0] + (bull_horn_r[1] - bull_horn_r[0]) * pow(t, 1.6))];

module bull_mirrored() {
    children();
    mirror([1, 0]) children();
}

module bull_head_shape() offset(r = 1) offset(delta = -1)
    polygon(concat(bull_head, [for (i = [len(bull_head) - 1 : -1 : 0]) [-bull_head[i].x, bull_head[i].y]]));

module bull_inside() offset(delta = -mark_line_w) bull_head_shape();

module bull_nose_shape() hull() bull_mirrored() for (c = bull_nose) translate([c.x, c.y]) circle(c.z);

module bull_drawing() {
    mascot_outline() bull_head_shape();
    intersection() {
        bull_head_shape();
        mascot_outline() bull_nose_shape();
    }
    bull_mirrored() {
        // Horns and ears only from the head outline outwards.
        difference() {
            union() {
                mascot_chain(bull_horn);
                mascot_chain(bull_ear);
            }
            bull_inside();
        }
        mascot_chain(bull_brow);
        mascot_chain(bull_eye);
        mascot_chain(bull_nostril);
    }
    translate([bull_ring.x, bull_ring.y]) difference() {
        circle(bull_ring[2] + bull_ring[3]);
        circle(bull_ring[2] - bull_ring[3]);
    }
}

// Eagle head in profile, beak to +X, as the eagle decoration on the vehicle: outline of the
// head with a hooked beak and a jagged neck (feathers); angry brow, eye, beak line and nostril.
eagle_path = [
    [[-9, -10.5], [-10.5, -3], [-9.5, 6], [-1, 9.5]],
    [[-1, 9.5], [3, 10.8], [6.5, 8.5], [8.2, 6.4]],
    [[8.2, 6.4], [12.5, 7.2], [17, 3.5], [14.4, -3.6]],
    [[14.4, -3.6], [14.1, -1.6], [13.5, -0.7], [12.6, -0.8]],
    [[12.6, -0.8], [10.5, -1.4], [8.5, -1.2], [7.2, -2]],
    [[7.2, -2], [4.5, -4], [3.5, -7.5], [3.6, -10.5]],
];
// Neck bottom from the front to the back: feather points down, notches up.
eagle_neck = [[2.1, -8.6], [0.6, -10.5], [-0.9, -8.6], [-2.4, -10.5], [-3.9, -8.6], [-5.4, -10.5], [-6.9, -8.6]];
// [x, y, r] chains.
eagle_brow = [[2.4, 6.5, 0.5], [5, 6.1, 0.45], [7.6, 5.2, 0.35]];
eagle_eye = [5, 4.2, 1.1];
eagle_beak_line = [[8.2, 6.4, 0.4], [7.6, 3.6, 0.4], [7.4, 1.3, 0.4], [10.1, 0.4, 0.38], [12.8, -0.6, 0.3]];
eagle_nostril = [[9.5, 4.4, 0.35], [10.2, 4.2, 0.45]];
eagle_feathers = [
    [[-7.4, -1.5, 0.4], [-5.6, -4.2, 0.4]],
    [[-4.2, -0.6, 0.4], [-2.4, -3.3, 0.4]],
    [[-5.3, -5.6, 0.4], [-3.5, -8.1, 0.4]],
    [[-1.6, -4.6, 0.4], [0.2, -7.3, 0.4]],
];
eagle_pts = concat([for (s = eagle_path) each bezier_pts(s)], [eagle_path[5][3]], eagle_neck);
eagle_x = [min([for (p = eagle_pts) p.x]), max([for (p = eagle_pts) p.x])];
eagle_y = [min([for (p = eagle_pts) p.y]), max([for (p = eagle_pts) p.y])];

module eagle_drawing() {
    mascot_outline() offset(r = 0.5) offset(delta = -0.5) polygon(eagle_pts);
    mascot_chain(eagle_brow);
    translate([eagle_eye.x, eagle_eye.y]) circle(eagle_eye.z);
    mascot_chain(eagle_beak_line);
    mascot_chain(eagle_nostril);
    for (f = eagle_feathers) mascot_chain(f);
}

// Shark head in profile after the user's cartoon: snout to +X, tall dorsal fin, wide open mouth
// with big teeth, angry brow, eye, nostril and gills; cut behind the gills (no pectoral fin).
// Straight segments are Beziers with the control points on the ends.
shark_path = [
    [[-3.75, 4.1], [2, 3.9], [8, 3.3], [11.25, 1.1]],
    [[11.25, 1.1], [11.8, 0.6], [11.3, -0.1], [10.5, -0.4]],
    [[10.5, -0.4], [9.6, -0.8], [8.8, -1.2], [8.1, -1.65]],
    [[8.1, -1.65], [4, -2.4], [-2, -2.9], [-7.35, -3.75]],
    [[-7.35, -3.75], [-4.5, -5.8], [0, -6.8], [3.4, -6.5]],
    [[3.4, -6.5], [4.2, -7.1], [3.9, -8.4], [2.6, -8.9]],
    [[2.6, -8.9], [-1, -9.6], [-7, -9], [-11.6, -7.5]],
    [[-11.6, -7.5], [-12.6, -3], [-12.6, 1], [-11.6, 3.8]],
    [[-11.6, 3.8], [-11, 5], [-10.6, 7.5], [-10.5, 10.1]],
    [[-10.5, 10.1], [-8, 9.2], [-5.5, 6.5], [-3.75, 4.1]],
];
// Teeth on the jaw lines (upper and lower path segment): [x, y on the line], upper ones point down.
shark_upper_teeth = [[-5.2, -3.43], [-3, -3.14], [-0.8, -2.86], [1.4, -2.6], [3.6, -2.32], [5.8, -2.02]];
shark_lower_teeth = [[-4.1, -5.42], [-1.9, -6.07], [0.3, -6.45], [2.5, -6.55]];
// [width, height] upper, lower; the base starts this far inside the line so it joins the outline.
shark_tooth = [[1.8, 2], [1.6, 1.5]];
shark_tooth_root = 0.4;
shark_brow = [[-2.6, 2.5, 0.35], [1.2, 1.7, 0.3]];
shark_eye = [-0.4, 1.1, 0.75];
shark_nostril = [[6.6, 0.4, 0.28], [7.5, 0.1, 0.28]];
shark_gills = [for (x = [-10.1, -8.95, -7.8]) [[x + 0.2, -5, 0.35], [x - 0.2, -6, 0.35], [x + 0.2, -6.9, 0.35]]];
shark_pts = [for (s = shark_path) each bezier_pts(s)];
shark_x = [min([for (p = shark_pts) p.x]), max([for (p = shark_pts) p.x])];
shark_y = [min([for (p = shark_pts) p.y]), max([for (p = shark_pts) p.y])];

module shark_tooth(dir, size) polygon([[-size.x / 2, -dir * shark_tooth_root], [size.x / 2, -dir * shark_tooth_root], [0, dir * size.y]]);

module shark_drawing() {
    mascot_outline() offset(r = 0.3) offset(delta = -0.3) polygon(shark_pts);
    for (t = shark_upper_teeth) translate(t) shark_tooth(-1, shark_tooth[0]);
    for (t = shark_lower_teeth) translate(t) shark_tooth(1, shark_tooth[1]);
    mascot_chain(shark_brow);
    mascot_chain(shark_nostril);
    translate([shark_eye.x, shark_eye.y]) circle(shark_eye.z);
    for (g = shark_gills) mascot_chain(g);
}

// Tiger head, front view, after the user's AI-generated emblem: head outline with pointed
// ears, inner ear lines, forehead and cheek stripes, angry brows and eyes, nose, whisker pads and a
// roaring mouth with fangs and tongue. Right half, mirrored. Stripes taper to their tips.
tiger_path = [
    [[0, 10.35], [2, 10.4], [4, 9.7], [5.4, 8.95]],
    [[5.4, 8.95], [7, 9.8], [8.4, 10.4], [9.5, 10.35]],
    [[9.5, 10.35], [10.2, 10.3], [10.4, 9.3], [10.3, 8.3]],
    [[10.3, 8.3], [10.2, 7], [9.6, 5.6], [9, 4.7]],
    [[9, 4.7], [9.8, 3.4], [10.3, 1.5], [10.3, 0]],
    [[10.3, 0], [10.3, -2.5], [9.2, -4.2], [7.6, -5.3]],
    [[7.6, -5.3], [6.4, -6], [5, -6.1], [4.4, -6.6]],
    [[4.4, -6.6], [3.7, -7.4], [3, -10.3], [0, -10.35]],
];
// [x, y, r] chains.
tiger_ear = [[8.9, 9.2, 0.25], [6.8, 7.3, 0.4], [9, 4.9, 0.4]];
tiger_stripes = [
    [[0, 9.6, 0.45], [0, 5.8, 0.2]],
    [[2.6, 9.4, 0.5], [1.7, 6.6, 0.2]],
    [[7.4, 4, 0.2], [8.1, 1.5, 0.45], [8.6, -0.4, 0.5]],
    [[5.5, 1.5, 0.2], [7.8, 1.9, 0.45]],
    [[5.8, -0.1, 0.2], [9.6, -0.6, 0.5]],
    [[5.7, -1.9, 0.2], [8.4, -3.3, 0.55]],
];
tiger_brow = [[1.2, 3.1, 0.35], [3, 3.9, 0.45], [4.6, 4.6, 0.45], [5.7, 4.45, 0.25]];
tiger_eye_lid = [[2.1, 3.1, 0.3], [2.6, 2.2, 0.35], [3.5, 1.8, 0.35], [4.4, 2.2, 0.35], [4.95, 3.85, 0.3]];
tiger_pupil = [3.5, 3.3, 0.42];
// Whisker pad: Bezier centre line from beside the nose to the mouth corner.
tiger_whisker_path = [[3.9, 0.85], [4.8, 0.1], [4.8, -1.3], [4.3, -1.95]];
// Nose: hull of these circles and their mirror, filled; philtrum down to the upper lip.
tiger_nose = [[1.5, 0.6, 0.5], [0, -0.9, 0.55]];
tiger_philtrum = [[0, -0.9, 0.35], [0, -2.25, 0.35]];
// Mouth outline, right half from the upper lip middle to the bottom middle.
tiger_mouth_path = [
    [[0, -2.25], [1.4, -2.45], [3, -2.15], [4.3, -1.95]],
    [[4.3, -1.95], [4.2, -4.5], [3.6, -7.2], [2.4, -8]],
    [[2.4, -8], [1.6, -8.45], [0.8, -8.4], [0, -8.4]],
];
// Fangs: [x, base y, base width, tip y].
tiger_fangs = [[2.4, -2.2, 1, -4.3], [2.2, -7.75, 0.9, -6.2]];
tiger_tongue = [[1, -7.4, 0.35], [1.1, -6, 0.35], [1, -5.25, 0.35], [0.7, -4.85, 0.35], [0.3, -4.9, 0.35], [0, -5.15, 0.35]];

tiger_pts = [for (s = tiger_path) each bezier_pts(s)];
tiger_mouth = concat([for (s = tiger_mouth_path) each bezier_pts(s)], [[0, -8.4]]);
tiger_whisker_pad = [for (i = [0 : 8]) concat(bezier(tiger_whisker_path, i / 8), 0.25 + 0.15 * min(1, i / 3))];
tiger_x = max([for (p = tiger_pts) p.x]);
tiger_y = [min([for (p = tiger_pts) p.y]), max([for (p = tiger_pts) p.y])];

module tiger_head_shape() offset(r = 0.3) offset(delta = -0.3)
    polygon(concat(tiger_pts, [for (i = [len(tiger_pts) - 1 : -1 : 1]) [-tiger_pts[i].x, tiger_pts[i].y]]));

module tiger_mouth_shape()
    polygon(concat(tiger_mouth, [for (i = [len(tiger_mouth) - 2 : -1 : 1]) [-tiger_mouth[i].x, tiger_mouth[i].y]]));

module tiger_drawing() {
    mascot_outline() tiger_head_shape();
    mascot_outline() tiger_mouth_shape();
    hull() bull_mirrored() for (c = tiger_nose) translate([c.x, c.y]) circle(c.z);
    mascot_chain(tiger_philtrum);
    bull_mirrored() {
        mascot_chain(tiger_ear);
        for (s = tiger_stripes) mascot_chain(s);
        mascot_chain(tiger_brow);
        mascot_chain(tiger_eye_lid);
        translate([tiger_pupil.x, tiger_pupil.y]) circle(tiger_pupil.z);
        mascot_chain(tiger_whisker_pad);
        mascot_chain(tiger_tongue);
        for (f = tiger_fangs) polygon([[f.x - f[2] / 2, f.y], [f.x + f[2] / 2, f.y], [f.x, f[3]]]);
    }
}

function mascot_size(name) =
    name == "bull" ? [2 * bull_x, bull_y[1] - bull_y[0]] :
    name == "eagle" ? [eagle_x[1] - eagle_x[0], eagle_y[1] - eagle_y[0]] :
    name == "shark" ? [shark_x[1] - shark_x[0], shark_y[1] - shark_y[0]] :
    name == "tiger" ? [2 * tiger_x, tiger_y[1] - tiger_y[0]] :
    assert(false, str("unknown mascot ", name));

module mascot_mark(name) {
    if (name == "bull") translate([0, -(bull_y[0] + bull_y[1]) / 2]) bull_drawing();
    else if (name == "shark") translate([-(shark_x[0] + shark_x[1]) / 2, -(shark_y[0] + shark_y[1]) / 2]) shark_drawing();
    else if (name == "eagle") translate([-(eagle_x[0] + eagle_x[1]) / 2, -(eagle_y[0] + eagle_y[1]) / 2]) eagle_drawing();
    else if (name == "tiger") translate([0, -(tiger_y[0] + tiger_y[1]) / 2]) tiger_drawing();
    else assert(false, str("unknown mascot ", name));
}
