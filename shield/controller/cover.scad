// Controller cover: palm rest (rear wall), lid and side walls in one piece, a flap hinged
// at the floor rear edge (layout in lib/controller_layout.scad). Fitting: hold it open,
// shifted hinge_slide to +X, lower the hubs into the floor groove and slide it -X so the
// pin stubs go into the rings, then close it: the side walls drop into the steps along
// the floor sides, which stop it sliding back. In use the hand keeps it shut. Open it for the
// battery, power switch, reset and USB. Printed top face down.

include <../lib/controller_layout.scad>

joystick = pcb_part(pcb_controller_parts, "U$1");
// Wide enough that the tilted stick does not touch the edge (user). The hole runs out
// through the lid front edge, so opening, the lid swings back past the cap.
joystick_hole_d = 31;
// Stick centre measured on the print (user): 33 from the left outer wall, 50 from the rear face.
// That is 3 left of the Eagle position, y as Eagle, but the measured stick leant 1 left, so x is -2,
// and y was 1 back as a margin. Then the user moved it 1 right and 1 forward.
joystick_hole_offset = [-1, 0];
// Wall extension bottom above the step floor.
wall_ext_gap_z = 0.2;
// Finger notch for opening: half round in the right wall bottom edge, near the front.
notch_w = 10;
notch_y = block_y0 - 8;
// Triangles from the lid to the side walls at the front end, legs from the inner faces;
// small enough to stay clear of the Nano and the radio.
gusset_leg = 7;
gusset_t = 2;
// Pair number (pair_no) engraved on both side walls. Shallow, so wall_min of the 2 mm wall stays.
pair_no_size = 6;
pair_no_depth = side_t - wall_min;
// Middle of the flat part of the side face.
pair_no_y = (rear_y + rear_r + block_y0) / 2;
pair_no_z = (top_z - edge_r) / 2;

function hub_x0(c) = knuckle_x0(c) + knuckle_w + hinge_cl;

assert(hub_x0(hinge_x[2]) + hub_w + hinge_slide <= case_x1, "shifted hub past the case side");
assert(knuckle_x0(hinge_x[0]) - hinge_slide - hinge_cl >= case_x0 + side_t, "hinge slide gap cuts the side wall");
assert(joystick[3] + joystick_hole_offset.x - joystick_hole_d / 2 >= case_x0 + side_t + wall_min, "joystick hole cuts the side wall");
// The cavity is the outer front view inset by side_t, so the lid must be as thick.
assert(notch_y + notch_w / 2 <= block_y0 - joint_cl - 1, "finger notch runs out of the cover front end");
assert(lid_t == side_t, "lid and side walls differ in thickness");
assert(lid_under_z - pcb_top_z - pcb_part_height("SINGLE_18650_HOLDER") >= battery_cl, "lid too close to the battery holder");
assert(top_z <= pcb_top_z + joystick_lift + joystick_cap_top - joystick_cap_h, "joystick cap below the lid top");

module cover_shell() {
    difference() {
        intersection() {
            cover_outer();
            translate([case_x0 - 1, rear_y - 1, 0]) cube([case_w + 2, block_y0 - joint_cl - rear_y + 1, top_z + 1]);
        }
        front_extrude(rear_y + rest_t, block_y0 + 1) offset(r = -side_t) front_profile();
    }
}

// Below the cover bottom: a plane from z = dz at the cover front end, close_gap higher at the axis.
module below_bottom(dz = 0) {
    len = block_y0 - joint_cl - rear_y;
    translate([0, block_y0 - joint_cl, dz]) rotate([-atan(close_gap / len), 0, 0])
        translate([case_x0 - 1, -2 * len, -20]) cube([case_w + 2, 3 * len, 20]);
}

// Room for the rings to turn in, everywhere but at the hubs; wider over the rings.
module hinge_cut() {
    difference() {
        hinge_extrude(case_x0 - 1, case_w + 2) circle(hinge_r + hinge_cl);
        for (c = hinge_x) translate([hub_x0(c), rear_y - 10, -20]) cube([hub_w, 20, 40]);
    }
    for (c = hinge_x) hinge_extrude(knuckle_x0(c) - hinge_cl, knuckle_w + 2 * hinge_cl) circle(ring_cut_r);
}

// Hub with the pin stub through the ring.
module hinge_hub(c) {
    hinge_extrude(hub_x0(c), hub_w) hub_profile();
    hinge_extrude(knuckle_x0(c) - stub_out, hub_x0(c) - knuckle_x0(c) + stub_out + eps) circle(d = hinge_pin_d);
}

// Up to close_gap, into the side wall above the raised bottom.
module wall_extensions() difference() {
    for (m = [0, 1]) mirror_x(m)
        translate([case_x0, wall_ext_y0, -wall_ext_h]) cube([side_t, block_y0 - joint_cl - wall_ext_y0, wall_ext_h + close_gap + eps]);
    below_bottom(-wall_ext_h + wall_ext_gap_z);
}

module gussets() for (m = [0, 1]) mirror_x(m)
    translate([case_x0 + side_t - eps, block_y0 - joint_cl, lid_under_z + eps]) rotate([90, 0, 0])
        linear_extrude(gusset_t) polygon([[0, 0], [gusset_leg, 0], [0, -gusset_leg]]);

module controller_cover() {
    difference() {
        union() {
            difference() {
                cover_shell();
                hinge_cut();
                below_bottom();
            }
            for (c = hinge_x) hinge_hub(c);
            wall_extensions();
            gussets();
        }
        translate([0, 0, lid_under_z - 1]) linear_extrude(lid_t + 2) hull() {
            translate([joystick[3], joystick[4]] + joystick_hole_offset) circle(d = joystick_hole_d);
            translate([joystick[3] + joystick_hole_offset.x - joystick_hole_d / 2, block_y0 - 1]) square([joystick_hole_d, 2]);
        }
        translate([case_x1 - side_t - 1, notch_y, -wall_ext_h]) rotate([0, 90, 0]) cylinder(d = notch_w, h = side_t + 2);
        // Text reads upright from outside on each side.
        for (m = [[[0, 0, 1, case_x1], [1, 0, 0, pair_no_y], [0, 1, 0, pair_no_z]],
                  [[0, 0, -1, case_x0], [-1, 0, 0, pair_no_y], [0, 1, 0, pair_no_z]]])
            multmatrix(m) label(pair_no, pair_no_size, pair_no_depth);
    }
}

translate([0, 0, top_z]) rotate([180, 0, 0]) controller_cover();
