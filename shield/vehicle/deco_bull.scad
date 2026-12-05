// Bull head decoration, hangs on a gun block deco_hook. Symmetric, so one print fits either side.
// Modeled in the hook frame (see deco_hook in gun_block.scad): x = 0 on the hook, y = 0 on the
// wall front face (the head's flat back), z = 0 at the hook gap bottom; the head looks to +Y.
// Printed back face down: every feature leans forward at 45 deg or more, so no supports.

include <../lib/common.scad>
use <gun_block.scad>

bottom_z = -3.5;
top_z = 14.5;
// [x, y, z, r] along each horn, base to tip (right horn; the left one is mirrored).
horn = [
    [6, 4, 10, 2.0],
    [8.5, 8, 11.5, 1.7],
    [10, 12, 12.8, 1.3],
    [10.3, 15.5, 13.6, 0.9],
    [9.6, 17.5, 13.8, 0.6],
];
eye = [3.6, 12.2, 5.6];
eye_r = 1.4;
nostril = [2.4, 18, 1.2];
nostril_r = 1.0;
ring_z = -1;
ring_r = 2.2;
ring_t = 0.7;

module blob(p, r) translate([p[0], p[1], p[2]]) sphere(r);

module mirrored() {
    children();
    mirror([1, 0, 0]) children();
}

module skull() {
    hull() {
        translate([-7, 0, -1]) cube([14, 1, 14]);
        mirrored() blob([4.5, 10.5, 10], 2);
        mirrored() blob([5, 9, 4], 2);
    }
}

module muzzle() {
    hull() {
        translate([-5.5, 0, bottom_z]) cube([11, 1, 8]);
        mirrored() blob([3.2, 16, 1.5], 2);
        mirrored() blob([3.0, 15.5, -1.5], 2);
    }
}

// Angry brow: low at the centre, rising outwards over the eyes.
module brow() mirrored() hull() {
    blob([0.8, 13.2, 6.6], 1.1);
    blob([5.2, 11.8, 8.4], 1.2);
}

// The base blobs reach back to the flat back so nothing hangs over the bed.
module ear() mirrored() hull() {
    blob([6.2, 1, 6.5], 1.6);
    blob([6.2, 4, 6.5], 1.6);
    blob([9.2, 8.5, 6], 0.9);
}

module horns() mirrored() {
    hull() {
        blob([horn[0][0], 1, horn[0][2]], horn[0][3]);
        blob(horn[0], horn[0][3]);
    }
    for (i = [0 : len(horn) - 2]) hull() {
        blob(horn[i], horn[i][3]);
        blob(horn[i + 1], horn[i + 1][3]);
    }
}

module nose_ring() translate([0, 17.6, ring_z]) rotate([90, 0, 0]) rotate_extrude() translate([ring_r, 0]) circle(ring_t);

module deco_bull() {
    difference() {
        intersection() {
            union() {
                skull();
                muzzle();
                brow();
                ear();
                horns();
                nose_ring();
            }
            translate([-20, 0, bottom_z]) cube([40, 30, 30]);
        }
        mirrored() blob(eye, eye_r);
        mirrored() translate([nostril[0], nostril[1], nostril[2]]) scale([1, 1.6, 1]) sphere(nostril_r);
        deco_mount_cut();
    }
}

// Two copies: one for each side of the wall.
for (x = [-17.5, 17.5]) translate([x, 0, 0]) rotate([90, 0, 0]) deco_bull();
