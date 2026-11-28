// Controller cover hinge: a floor piece with three case rings, printed like the case (front
// face down), and a palm rest piece with three hubs and pin stubs, printed like the cover
// (top face down). Ring width = pin length in the ring 4 / 5 / 6 (notches 1 / 2 / 3).
// Check: the stubs print round (no sagging tip), the rest piece slides in sideways (from
// +X), turns about 105 deg without binding and has little play. knuckle_w in
// lib/controller_layout.scad takes the winner.

include <../lib/controller_layout.scad>

widths = [4, 5, 6];
unit = 22;
floor_d = 12;
wall_h = 8;
len_x = unit * len(widths);

function ring_x0(i) = i * unit + 9;
function hub_x(i) = ring_x0(i) + widths[i] + hinge_cl;

module notches(n, p) for (k = [1 : n]) translate(p + [(k - 2) * 2.5, 0, 0]) cube([1.2, 2.4, 2.4], center = true);

module floor_piece() {
    difference() {
        union() {
            difference() {
                translate([0, rear_y, case_z0]) cube([len_x, floor_d, floor_t]);
                difference() {
                    hinge_extrude(-1, len_x + 2) circle(hinge_r + hinge_cl);
                    for (i = [0 : len(widths) - 1]) translate([ring_x0(i), rear_y - 10, case_z0 - 1]) cube([widths[i], 20, 20]);
                }
            }
            for (i = [0 : len(widths) - 1]) hinge_extrude(ring_x0(i), widths[i]) ring_profile();
        }
        hinge_extrude(-1, len_x + 2) pin_hole_profile();
        for (i = [0 : len(widths) - 1]) notches(i + 1, [ring_x0(i) + widths[i] / 2, rear_y + floor_d / 2, case_z0]);
    }
}

module rest_piece() {
    difference() {
        union() {
            difference() {
                translate([0, rear_y, 0]) cube([len_x, rest_t, wall_h]);
                difference() {
                    hinge_extrude(-1, len_x + 2) circle(hinge_r + hinge_cl);
                    for (i = [0 : len(widths) - 1]) translate([hub_x(i), rear_y - 10, -20]) cube([hub_w, 20, 40]);
                }
                for (i = [0 : len(widths) - 1]) hinge_extrude(ring_x0(i) - hinge_cl, widths[i] + 2 * hinge_cl) circle(ring_cut_r);
            }
            for (i = [0 : len(widths) - 1]) {
                hinge_extrude(hub_x(i), hub_w) hub_profile();
                hinge_extrude(ring_x0(i) - 0.5, hub_x(i) - ring_x0(i) + 0.5 + eps) circle(d = hinge_pin_d);
            }
        }
        for (i = [0 : len(widths) - 1]) notches(i + 1, [ring_x0(i) + widths[i] / 2, rear_y + rest_t, wall_h / 2]);
    }
}

translate([0, 0, rear_y + floor_d]) rotate([-90, 0, 0]) floor_piece();
translate([0, 40, wall_h]) rotate([180, 0, 0]) rest_piece();
