// Decoration mount fit: a wall piece with one decoration pocket, printed like the gun block (on
// the wall rear face), and three dummy decorations with a tab, printed back face down like the
// real ones. Notches: 1 = tab gap 0.2 thick / 0.1 wide, 2 = 0.2 / 0.2, 3 = 0.4 / 0.2.
// Drop each dummy into the pocket from above: it should seat flush on the wall with no play
// and still lift off by hand. deco_tab_gap_y and deco_tab_cl_x in gun_block.scad take the winner.

include <../lib/common.scad>
use <../vehicle/gun_block.scad>

variants = [[0.2, 0.1], [0.2, 0.2], [0.4, 0.2]];
wall_t = 4;
wall_size = [20, 22];
wall_z0 = -6;
dummy_size = [16, 9, 17];
dummy_z0 = -3.5;

module wall_piece() {
    translate([-wall_size.x / 2, -wall_t, wall_z0]) cube([wall_size.x, wall_t, wall_size.y]);
    deco_hook();
}

module dummy(v, n) {
    difference() {
        translate([-dummy_size.x / 2, 0, dummy_z0]) cube(dummy_size);
        deco_mount_cut(v[0], v[1]);
        for (k = [1 : n]) translate([-dummy_size.x / 2 + 1 + k * 2.5, dummy_size.y, dummy_z0 + dummy_size.z])
            cube([1.2, 2.4, 2.4], center = true);
    }
}

translate([0, 0, wall_t]) rotate([90, 0, 0]) wall_piece();
for (i = [0 : len(variants) - 1])
    translate([(i + 1) * 22, 0, 0]) rotate([90, 0, 0]) dummy(variants[i], i + 1);
