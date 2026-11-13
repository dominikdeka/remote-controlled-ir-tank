// Gun block: raked block with the barrel bore, the TSOP pair seat on top and the wall
// as its rear part. Modeled in assembly orientation: x = 0 on the barrel axis, y = 0
// at the wall rear face, z = 0 on the base plate top. Printed on the wall rear face,
// so the barrel bore is vertical and round.
// The barrel slides in from the front until its rear end is flush with the wall rear
// face (press the block rear on the table). It is held by friction (barrel_fit_cl).

include <../lib/common.scad>
include <../lib/parts.scad>
use <barrel.scad>

// As wide as the caster spacer below the plate, so the two read as one nose.
block_w = caster_plate.x;
block_h = 40;
// Flat top for the TSOP pair, from the wall rear face; the front face leans back by block_rake.
block_top_len = 20;
block_rake = 30;
// Wall: full plate width, sides sloping down to wall_side_h.
wall_w = 100;
wall_t = 4;
wall_side_h = 15;
// Foot on the plate: two M3 screws (nuts under the base plate) and two hooks.
flange_t = 3;
flange_len = 12;
flange_front_w = 84;
flange_hole_x = 25;
flange_hole_y = 8;
// L hooks under the flange: put them through the plate slots with the block shifted
// forward, then slide it back until the stems stop on the slot rear ends. The feet point
// back (-Y) and end on the wall rear face, so the block still prints without supports.
hook_x = 37;
hook_w = 5;
hook_stem_len = 4;
hook_foot_len = 4;
hook_foot_t = 2.5;
// Play between the foot and the plate underside. From test/flange_hook.
hook_vcl = 0.2;
// Added to the slot width and length.
hook_slot_cl = 0.4;
// Decoration pockets on the wall front face, one per side, near the middle of the wall wing,
// moved 2 mm inwards from the exact middle (user choice). A decoration has a flat tab on its back that drops into the pocket from above,
// with straight walls for a tight fit. The pocket is closed at the sides, so its front plate
// prints as a bridge on the wall rear face. A decoration may cover the flange screw (lift
// it off to reach the screw) but must float above the screw head.
deco_hook_x = (block_w / 2 + wall_w / 2) / 2 - 2;
// Pocket floor (inside).
deco_hook_z = 10;
// Slot inside the pocket: [width, depth from the wall, height]. Depth is whole layers.
deco_slot = [6, 3, 7];
deco_pocket_floor = 2.5;
// Gap between the decoration tab and the slot, from test/deco_hook: thickness (total, whole
// layers, the tab prints flat on the bed) and width (each side).
deco_tab_gap_y = 0.2;
deco_tab_cl_x = 0.2;
// Around the pocket outside in the decoration cavity.
deco_cavity_cl = 0.3;
// M3 head height under the pocket, nominal.
m3_head_h = 3;
barrel_axis_z = 15;
// From test/barrel_fit (two notches).
barrel_fit_cl = 0.2;
tsop = tsop1730;
tsop_seat_depth = 3;
// Under the lens ends of the pair; the bodies rest on it, the legs go down between.
tsop_ledge = 2;
// [width, height] of the wire channel from the TSOP legs out of the wall rear face.
tsop_wire_channel = [6, 5];
// Dome radius is 2.75; the whole lens must stay above the block top.
min_lens_above_top = 3.5;

block_len = block_top_len + block_h * tan(block_rake);
bore_d = barrel_od() + barrel_fit_cl;
tsop_y = block_top_len / 2;
tsop_floor_z = block_h - tsop_seat_depth;
wire_z = barrel_axis_z + bore_d / 2 + wall_min;

function gun_block_len() = block_len;
function gun_block_wall_w() = wall_w;
function gun_block_wall_t() = wall_t;
function gun_block_barrel_z() = barrel_axis_z;
function gun_block_tsop_seat() = [0, tsop_y, tsop_floor_z];
function gun_block_holes() = [for (sx = [-1, 1]) [sx * flange_hole_x, flange_hole_y]];
function gun_block_hooks() = [for (sx = [-1, 1]) [sx * hook_x, 0]];
// Slot y range from the hook origin, for the plate edge check.
function hook_slot_y(cl = hook_slot_cl) = [hook_foot_len - cl / 2, 2 * hook_foot_len + hook_stem_len + cl / 2];
function hook_slot_w(cl = hook_slot_cl) = hook_w + cl;
function gun_block_deco_hooks() = [for (sx = [-1, 1]) [sx * deco_hook_x, wall_t, deco_hook_z]];
function wall_top_z(x) = wall_side_h + (wall_w / 2 - abs(x)) * (block_h - wall_side_h) / (wall_w / 2 - block_w / 2);

assert(tsop_lens_h(tsop) - tsop_seat_depth >= min_lens_above_top, "TSOP seat too deep, lens would be covered");
assert(tsop_y + (2 * tsop_depth(tsop) + clearance) / 2 + wall_min <= block_top_len, "TSOP pocket does not fit the flat top");
assert(bore_d + 2 * wall_min <= block_w, "block too narrow for the barrel");
assert(hook_x + hook_w / 2 <= flange_front_w / 2, "hook sticks out of the flange side");
assert(deco_hook_z - deco_pocket_floor >= flange_t + m3_head_h + 1, "decoration pocket too low over the screw head");
assert(deco_hook_z + deco_slot.z <= wall_top_z(deco_hook_x + deco_pocket_size().x / 2) - wall_min, "decoration pocket above the wall top");
assert(hook_x - hook_w / 2 >= flange_hole_x + m3_nut_af, "hook too close to the screw nut");
assert(barrel_axis_z - bore_d / 2 >= wall_min, "barrel bore too low");
assert(wire_z + tsop_wire_channel.y <= tsop_floor_z - wall_min, "no room for the TSOP wires above the barrel");
echo(block_len = block_len, tsop_legs_max = tsop_floor_z - wire_z, lens_above_top = tsop_lens_h(tsop) - tsop_seat_depth);

// Top face at z = 0, pair centred on the origin, legs straight down into the cavity.
module tsop_seat_cut(t = tsop, depth = tsop_seat_depth, cavity_h = 10, ledge = tsop_ledge) {
    pocket = [tsop_w(t) + clearance, 2 * tsop_depth(t) + clearance];
    cavity = [pocket.x, pocket.y - 2 * ledge];
    assert(tsop_pin_back(t) + 0.5 <= cavity.y / 2, "ledge covers the legs");
    translate([-pocket.x / 2, -pocket.y / 2, -depth]) cube([pocket.x, pocket.y, depth + eps]);
    translate([-cavity.x / 2, -cavity.y / 2, -depth - cavity_h]) cube([cavity.x, cavity.y, cavity_h + eps]);
}

// Origin: hook centre in x, foot rear end in y, plate top in z. Hangs below z = 0.
module flange_hook(vcl = hook_vcl, t = base_plate_t) {
    stem_h = t + vcl;
    translate([-hook_w / 2, hook_foot_len, -stem_h]) cube([hook_w, hook_stem_len, stem_h + eps]);
    translate([-hook_w / 2, 0, -stem_h - hook_foot_t]) cube([hook_w, hook_foot_len + hook_stem_len, hook_foot_t]);
}

// Through slot in a plate with its top at z = 0, same origin as flange_hook in its final place.
module flange_hook_slot(cl = hook_slot_cl, t = base_plate_t) {
    y = hook_slot_y(cl);
    translate([-hook_slot_w(cl) / 2, y[0], -t - eps]) cube([hook_slot_w(cl), y[1] - y[0], t + 2 * eps]);
}

// Pocket outside, [x, y, z], y from the wall front face, z from the pocket floor bottom.
function deco_pocket_size() = [deco_slot.x + 2 * wall_min, deco_slot.y + wall_min, deco_pocket_floor + deco_slot.z];

// Origin: pocket centre in x, wall front face in y, slot floor in z.
module deco_hook() {
    size = deco_pocket_size();
    difference() {
        translate([-size.x / 2, -eps, -deco_pocket_floor]) cube([size.x, size.y + eps, size.z]);
        translate([-deco_slot.x / 2, -2 * eps, 0]) cube([deco_slot.x, deco_slot.y + 2 * eps, deco_slot.z + eps]);
    }
}

// Cut from a decoration whose back face lies on the wall front face, same origin as deco_hook:
// room for the pocket, open at the bottom, with the tab left standing in the slot.
module deco_mount_cut(gap_y = deco_tab_gap_y, cl_x = deco_tab_cl_x, cl = deco_cavity_cl, below = 30) {
    size = deco_pocket_size();
    tab = [deco_slot.x - 2 * cl_x, deco_slot.y - gap_y];
    // Lead-in on the tab's front bottom edge.
    chamfer = 0.8;
    difference() {
        translate([-size.x / 2 - cl, -1, -below]) cube([size.x + 2 * cl, size.y + cl + 1, below + deco_slot.z + cl]);
        translate([-tab.x / 2, 0, 0]) difference() {
            translate([0, -1, 0]) cube([tab.x, tab.y + 1, deco_slot.z + cl + eps]);
            translate([tab.x / 2, tab.y, 0]) rotate([45, 0, 0]) cube([tab.x + 2 * eps, chamfer * sqrt(2), chamfer * sqrt(2)], center = true);
        }
    }
}

module gun_block() {
    difference() {
        union() {
            hull() {
                translate([-block_w / 2, 0, 0]) cube([block_w, block_len, eps]);
                translate([-block_w / 2, 0, block_h - eps]) cube([block_w, block_top_len, eps]);
            }
            translate([0, wall_t, 0]) rotate([90, 0, 0]) linear_extrude(wall_t) polygon([
                [-wall_w / 2, 0], [wall_w / 2, 0], [wall_w / 2, wall_side_h],
                [block_w / 2, block_h], [-block_w / 2, block_h], [-wall_w / 2, wall_side_h],
            ]);
            linear_extrude(flange_t) polygon([
                [-wall_w / 2, 0], [wall_w / 2, 0], [wall_w / 2, wall_t],
                [flange_front_w / 2, flange_len], [-flange_front_w / 2, flange_len], [-wall_w / 2, wall_t],
            ]);
            for (p = gun_block_hooks()) translate([p.x, p.y, 0]) flange_hook();
            for (p = gun_block_deco_hooks()) translate(p) deco_hook();
        }
        translate([0, -eps, barrel_axis_z]) rotate([-90, 0, 0]) cylinder(d = bore_d, h = block_len + 2 * eps);
        translate([0, tsop_y, block_h]) tsop_seat_cut(cavity_h = tsop_floor_z - wire_z);
        translate([-tsop_wire_channel.x / 2, -eps, wire_z]) cube([tsop_wire_channel.x, tsop_y + eps, tsop_wire_channel.y]);
        // Teardrop tip points +Y, which is up when printed on the wall rear face.
        for (p = gun_block_holes())
            translate([p.x, p.y, flange_t]) rotate([-90, 0, 0]) teardrop(m3_d, flange_t, m3_cl);
    }
}

rotate([90, 0, 0]) gun_block();
