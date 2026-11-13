// Gun block hook fit: a base plate strip with three hook slots and M3 nut traps, and three
// flange pieces with hook_vcl 0.1, 0.2, 0.3 (notches = tenths). Each piece is printed like the
// gun block (on the wall rear face), the strip like the base plate (top face down).
// Put a hook through a slot with the piece shifted forward, slide it back to the stop,
// then screw it down: the hook should hold the flange flat on the plate without play.

include <../lib/common.scad>
use <../vehicle/gun_block.scad>

vcls = [0.1, 0.2, 0.3];
pitch = 30;
screw_dx = 12;
screw_y = 8;
piece_x = [-7, screw_dx + 7];
wall_t = 4;
wall_h = 12;
flange_t = 3;
flange_len = 12;
strip_y = [-5, 17];

module notches(n, x0, at) {
    for (k = [1 : n]) translate([x0 + k * 3, 0, 0]) translate(at) cube([1.6, 2.4, 2.4], center = true);
}

module plate_strip() {
    difference() {
        translate([-pitch / 2, strip_y[0], -base_plate_t]) cube([len(vcls) * pitch, strip_y[1] - strip_y[0], base_plate_t]);
        for (i = [0 : len(vcls) - 1]) translate([i * pitch, 0, 0]) {
            flange_hook_slot();
            translate([screw_dx, screw_y, -base_plate_t]) {
                hole(m3_d, base_plate_t, m3_cl);
                nut_trap(m3_nut_af, base_plate_t - nut_roof, m3_nut_cl);
            }
        }
    }
}

module flange_piece(vcl, n) {
    difference() {
        union() {
            translate([piece_x[0], 0, 0]) cube([piece_x[1] - piece_x[0], wall_t, wall_h]);
            translate([piece_x[0], 0, 0]) cube([piece_x[1] - piece_x[0], flange_len, flange_t]);
            flange_hook(vcl);
        }
        translate([screw_dx, screw_y, flange_t]) rotate([-90, 0, 0]) teardrop(m3_d, flange_t, m3_cl);
        notches(n, piece_x[0], [0, wall_t / 2, wall_h]);
    }
}

rotate([180, 0, 0]) plate_strip();
for (i = [0 : len(vcls) - 1])
    translate([i * pitch, 30, 0]) rotate([90, 0, 0]) flange_piece(vcls[i], i + 1);
