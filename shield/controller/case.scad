// Controller case: floor under the PCB and the button block on the PCB +Y edge, in one
// piece (layout in lib/controller_layout.scad). Printed on the block front face, so the
// button holes are round and the PCB standoffs and rests can be part of the floor.
// The block is open at the rear: the buttons (contacts bent) reach almost to the PCB edge
// and their wires go straight to the PCB. The cover (controller/cover.scad) hinges on
// three rings at the floor rear edge and its side walls drop into steps along the floor sides.

include <../lib/controller_layout.scad>
use <../lib/controller_mascots.scad>

// The user bends the button contacts, so the buttons reach 10 less than measured.
btn_reach = btn_depth - 10;
btn_panel_t = 3;
btn_spacing = 60;
// From test/button_hole: 24.2 with the clip recesses.
btn_hole_cl = 0.2;
// Floor strip between the buttons, tying the floor to the front panel.
tongue_w = 26;
standoff_d = 7;
joystick = pcb_part(pcb_controller_parts, "U$1");
// [x, y, d]: rests at least 3 clear of the PCB bottom pads (checked against the .brd,
// pads, holes and vias). The bottom-left one keeps clear of the battery holder lug; the
// top-right corner is full of Nano pins and resistor leads, so that rest sits left of
// SV1. The joystick is pressed down to click, so it gets one too.
rests = [[7, 3, 6], [69, 53, 5], [joystick[3], joystick[4], 8]];
// Engraved on the block top: the mascot of the matching vehicle decoration (pair_mascot),
// head to the front. The pair number is on the cover sides.
mark_depth = 0.6;
mark_margin = 0.8;

block_h = top_z - case_z0;
inner_h = block_h - 2 * block_wall;
// The front face edges end in a 45 deg flat on the bed, which widens the flat face.
front_flat_h = block_h - 2 * front_r + 2 * front_r * (sqrt(2) - 1);
btn_z = (case_z0 + top_z) / 2;
btn_x = [for (s = [-1, 1]) pcb_controller_size.x / 2 + s * btn_spacing / 2];
nut_top_z = -nut_roof;
// PCB screws at the board holes and the joystick module holes; all get a standoff and a floor nut.
screw_xy = concat([for (h = pcb_controller_holes) [h[1], h[2]]], joystick_holes);
joystick_screw_end_z = pcb_top_z + joystick_lift + pcb_thickness - joystick_screw_len;
// The block top is flat from the block rear face to the 45 deg flat of the front edge rounding.
top_flat_y1 = block_y1 - front_r * (2 - sqrt(2));
mark_y = (block_y0 + top_flat_y1) / 2;

function controller_case_buttons() = [for (x = btn_x) [x, block_y1, btn_z]];

assert(block_y1 - rear_y <= bed_size.z, "case does not fit the bed");
assert(btn_reach <= block_d, "buttons reach past the block rear into the PCB");
assert(btn_bezel_d <= front_flat_h, "bezel larger than the flat front face");
// Snap-in buttons, no nut: only the body and the clip recesses must fit.
assert(btn_hole_d + 2 * clearance <= inner_h, "button body does not fit the block height");
assert(btn_x[0] - btn_hole_d / 2 - btn_clip[1] >= case_x0 + block_wall + wall_min, "button clip recess cuts into the block end wall");
assert(tongue_w / 2 + clearance <= btn_spacing / 2 - btn_hole_d / 2, "floor strip hits the buttons");
assert(nut_top_z - m3_nut_h >= case_z0 + screw_hide, "PCB screw too short to pass the nut");
assert(joystick_screw_end_z <= nut_top_z - m3_nut_h && joystick_screw_end_z >= case_z0 + screw_hide, "joystick screw does not end between the nut and the case bottom");
assert(mascot_size(pair_mascot).y + 2 * mark_margin <= top_flat_y1 - block_y0, "mascot longer than the block top flat");
echo(floor_t = floor_t, block_h = block_h, btn_z = btn_z, inner_h = inner_h, front_flat_h = front_flat_h, case_w = case_w);

module case_body() {
    difference() {
        intersection() {
            case_outer();
            union() {
                translate([case_x0 - 1, block_y0, case_z0 - 1]) cube([case_w + 2, block_d + 1, block_h + 2]);
                translate([case_x0 - 1, rear_y - 1, case_z0 - 1]) cube([case_w + 2, block_y1 - rear_y + 2, floor_t + 1]);
            }
        }
        translate([case_x0 + block_wall, block_y0 - eps, case_z0 + block_wall])
            cube([case_w - 2 * block_wall, block_d - btn_panel_t + eps, inner_h]);
    }
}

module hinge_ring() hinge_extrude(0, knuckle_w) ring_profile();

// Room for the cover hubs, everywhere but at the rings.
module hinge_groove() difference() {
    hinge_extrude(case_x0 - 1, case_w + 2) circle(hinge_r + hinge_cl);
    for (c = hinge_x) translate([knuckle_x0(c), rear_y - 10, case_z0 - 1]) cube([knuckle_w, 20, 20]);
}

// Step along each floor side edge for the cover wall extensions, up to the block rear face.
module wall_steps() for (m = [0, 1]) mirror_x(m)
    translate([case_x0 - 1, wall_ext_y0 - 1, -wall_ext_h]) cube([1 + side_t + step_cl, block_y0 - wall_ext_y0 + 1, wall_ext_h + 1]);

module controller_case() {
    difference() {
        union() {
            difference() {
                case_body();
                hinge_groove();
                wall_steps();
            }
            for (c = hinge_x) translate([knuckle_x0(c), 0, 0]) hinge_ring();
            translate([(pcb_controller_size.x - tongue_w) / 2, block_y0 - eps, case_z0])
                cube([tongue_w, block_d - btn_panel_t + 2 * eps, floor_t]);
            // Started below z = 0 to merge with the floor.
            for (p = screw_xy) translate([p.x, p.y, -1]) cylinder(d = standoff_d, h = pcb_standoff_h + 1);
            for (r = rests) translate([r.x, r.y, -1]) cylinder(d = r.z, h = pcb_standoff_h + 1);
        }
        // Teardrop tips point -Y, which is up when printed on the block front face.
        for (p = screw_xy) translate([p.x, p.y, case_z0]) {
            rotate([90, 0, 0]) teardrop(m3_d, floor_t + pcb_standoff_h, m3_cl);
            // A closed hex tunnel from the bottom: the nut goes in from below and cannot fall into the floor.
            nut_trap(m3_nut_af, nut_top_z - case_z0, m3_nut_cl);
        }
        hinge_extrude(case_x0 - 1, case_w + 2) pin_hole_profile();
        for (b = controller_case_buttons())
            translate(b - [0, btn_panel_t, 0]) rotate([-90, 0, 0]) btn_hole_cut(btn_panel_t, btn_hole_cl);
        translate([pcb_controller_size.x / 2, mark_y, top_z - mark_depth]) linear_extrude(mark_depth + eps) mascot_mark(pair_mascot);
    }
}

translate([0, 0, block_y1]) rotate([-90, 0, 0]) controller_case();
