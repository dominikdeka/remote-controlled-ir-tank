// Decoration from a ready head mesh (made by tools/cut_head.scad), in the deco_hook frame of
// vehicle/gun_block.scad: x = 0 on the hook, y = 0 on the wall front face (the flat back), z = 0
// at the hook slot floor. The head is the child. Adds the mount: the head is cut above the flange
// and the screw head, and its neck is thickened at the back (hull of its cut face and a core
// around the mount cavity), so the mount block hides inside the neck.

include <common.scad>
use <../vehicle/gun_block.scad>

// Cuts the head off an animal model (the child) and places it in this frame, only turned to face
// +Y and scaled. Source model frame: head towards -Y, +Z up. back_y is the vertical cut that
// becomes the flat back; cut_z an optional horizontal cut under the jaw (drops a bust or the
// chest). The source point (centre_x, back_y, low_z) goes to (0, 0, bottom_z).
module cut_head(back_y, centre_x, low_z, head_scale, bottom_z, cut_z = -1000)
    scale(head_scale) translate([0, 0, bottom_z / head_scale]) rotate([0, 0, 180])
        translate([-centre_x, -back_y, -low_z]) intersection() {
            children();
            translate([-1000, -1000, cut_z]) cube([2000, 1000 + back_y, 2000]);
        }

// Over the flange and the screw head the decoration stays above bottom_z; further out, where only
// the plate is below, the jaw may hang lower, down to front_bottom_z. The step between them is a
// 45 deg slope, so the cut jaw needs no support.
module deco_keep_region(bottom_z, flange_y, front_bottom_z) rotate([90, 0, 90]) translate([0, 0, -20])
    linear_extrude(40) polygon([
        [0, bottom_z], [flange_y, bottom_z], [flange_y + bottom_z - front_bottom_z, front_bottom_z],
        [40, front_bottom_z], [40, 40], [0, 40],
    ]);

// wall_min around the mount cavity, rounded at the top.
module deco_core(bottom_z) {
    cavity = deco_mount_cavity();
    hull() {
        translate([-cavity.x - wall_min, 0, bottom_z]) cube([2 * (cavity.x + wall_min), cavity.y + wall_min, cavity.z - bottom_z]);
        for (sx = [-1, 1]) translate([sx * cavity.x, 0, cavity.z]) rotate([-90, 0, 0])
            cylinder(r = wall_min, h = cavity.y + wall_min, $fn = 24);
    }
}

module deco_head(bottom_z = -3.5, flange_y = 9, front_bottom_z = -9, neck_slice = 0.4) {
    difference() {
        union() {
            intersection() {
                children();
                deco_keep_region(bottom_z, flange_y, front_bottom_z);
            }
            hull() {
                deco_core(bottom_z);
                intersection() {
                    children();
                    translate([-20, 0, bottom_z]) cube([40, neck_slice, 40]);
                }
            }
        }
        deco_mount_cut();
    }
}
