// Controller layout shared by the case, the cover and the preview. Origin at the PCB
// lower-left corner, z = 0 on the floor top. One outer shape is split into the case
// (floor + button block) and the cover (palm rest + lid + side walls), so the joints are flush.

include <common.scad>
include <parts.scad>
include <pcb_controller.scad>

block_d = 24;
// Lid underside battery_cl above the battery holder (measured 21.4 above the PCB): the
// print came out about 0.7 lower than the model (block wall underside 23.5 vs 24.2).
block_above_pcb = 26.5;
battery_cl = 3;
block_wall = 2.4;
// The PCB screw (M3 x screw_len, head on the PCB) ends screw_hide above the case bottom.
screw_len = 10;
screw_hide = 0.6;
// Cover side walls, outside the PCB edges. The printed floor left 0.5 less beside the PCB
// than the model, so side_cl keeps play for the walls.
side_t = 2;
side_cl = 1;
// Palm rest = cover rear wall, rest_gap behind the PCB rear edge (the power switch body sits on the edge).
rest_t = 10;
rest_gap = 1.5;
lid_t = 2;
// Long top edges, the same along the cover and the block.
edge_r = 5;
rear_r = 8;
// Smaller on the front face, so the button bezel sits on the flat part.
front_r = 2.5;
// Cover front faces to the block rear face.
joint_cl = 0.2;
// Cover hinge, axis along X on the rear face at the floor top. The case has rings, the
// cover has hubs with a pin stub; the cover goes on open, shifted +X by hinge_slide, then
// slides -X so the stubs enter the rings. Closed, the side wall extensions stop it sliding back.
hinge_x = [15, 50, 85];
hinge_r = 4;
hinge_pin_d = 4;
hinge_cl = 0.4;
knuckle_w = 6;
hub_w = 3;
// The pin stub runs through the ring and stub_out past its left face, where a glued cap
// (controller/hinge_cap.scad) keeps the open cover from sliding off.
stub_out = 0.5;
hinge_slide = knuckle_w + 1;
// The cover side walls run on wall_ext_h below the floor top into a step along each floor side
// edge, as wide as the wall: stops sideways moves, so the pin stubs stay in. The whole wall
// bears on the step riser (the 1 mm lips of the first covers slid off it outwards).
// step_cl is the play (as the lips had).
wall_ext_h = 2;
step_cl = 0.3;
// The cover hangs on the pins, 0.2 low in the ring holes, and the printed stubs may sag.
// Its bottom touching the floor near the axis lifted the first print 5 at the front, so
// the cover bottom rises from 0 at its front end to close_gap at the axis.
close_gap = 0.8;

floor_t = screw_len - pcb_thickness - pcb_standoff_h + screw_hide;
// Half the floor, the largest that fits on the floor bottom edges.
bottom_r = floor_t / 2;
case_x0 = -side_t - side_cl;
case_x1 = pcb_controller_size.x + side_t + side_cl;
case_w = case_x1 - case_x0;
rear_y = -rest_gap - rest_t;
case_z0 = -floor_t;
block_y0 = pcb_controller_size.y;
block_y1 = block_y0 + block_d;
top_z = pcb_standoff_h + pcb_thickness + block_above_pcb;
wall_under_z = top_z - block_wall;
lid_under_z = top_z - lid_t;
pcb_top_z = pcb_standoff_h + pcb_thickness;
// Hinge axis [y, z].
hinge_axis = [rear_y, 0];
// The ring's top front quarter is filled out to a 45 deg face (prints on the block front
// face), so the cover is cut wider over the rings.
ring_cut_r = hinge_r * sqrt(2) + hinge_cl;
// Wall extensions start in front of the hinge cuts.
wall_ext_y0 = rear_y + ring_cut_r + 1;
// Joystick module on a pin header, joystick_lift above the PCB top, on printed sleeves
// (controller/joystick_sleeve.scad) at its two mounting holes on the button side (the header
// is on the battery side). M3 x joystick_screw_len from the module top, nuts in the floor.
joystick_lift = 10;
joystick_screw_len = 20;
joystick_sleeve_d = 6;
joystick_part = pcb_part(pcb_controller_parts, "U$1");
// Holes of the Eagle JOYSTICK-2AXIS-BUTTON package (13.97, +-10.16), turned by the part's 90 deg
// (kicad2scad exports board holes only); they go through the PCB.
joystick_holes = [for (s = [-1, 1]) [joystick_part[3] - s * 10.16, joystick_part[4] + 13.97]];
// Pair: the number on the cover sides (set the same veh_no in both sketches) and the mascot
// on the block top (lib/controller_mascots.scad: "bull", "eagle", "shark", "tiger", "rhino").
// Pairs (user): 0 bull, 1 eagle, 2 tiger, 3 rhino, 4 shark.
pair_no = "4";
pair_mascot = "shark";
function knuckle_x0(c) = c - knuckle_w / 2;

// m = 1: mirrored to the other side of the controller.
module mirror_x(m) if (m == 0) children(); else translate([case_x0 + case_x1, 0, 0]) mirror([1, 0, 0]) children();

// Box from p0 to p1, every edge rounded. A corner sphere takes its radius from r_back
// (corners at p0.y) or r_front (at p1.y), each [bottom, top]. bed_face = 1 or -1 and
// top_flat: the edges of the +Y / -Y face or the top face end in a 45 deg flat on that
// face, so they print without support when that face is on the bed.
module rounded_box(p0, p1, r_back, r_front, bed_face = 0, top_flat = false) {
    hull() for (xs = [0, 1], ys = [0, 1], zs = [0, 1]) {
        r = (ys == 0 ? r_back : r_front)[zs];
        c = [xs == 0 ? p0.x + r : p1.x - r, ys == 0 ? p0.y + r : p1.y - r, zs == 0 ? p0.z + r : p1.z - r];
        flat_r = r * (sqrt(2) - 1);
        translate(c) sphere(r);
        if (bed_face != 0 && ys == (bed_face > 0 ? 1 : 0))
            translate([c.x, bed_face > 0 ? p1.y - eps : p0.y, c.z]) rotate([-90, 0, 0]) cylinder(r = flat_r, h = eps);
        if (top_flat && zs == 1) translate([c.x, c.y, p1.z - eps]) cylinder(r = flat_r, h = eps);
    }
}

// The case: rear edges rounded rear_r (palm), long edges edge_r, front face edges front_r,
// bottom edges bottom_r. Only the floor (below z = 0) reaches the palm, so the long top
// edges keep edge_r over the whole block.
module case_outer() {
    intersection() {
        hull() {
            rounded_box([case_x0, rear_y, case_z0], [case_x1, rear_y + 2 * rear_r, top_z],
                [bottom_r, rear_r], [bottom_r, rear_r], top_flat = true);
            rounded_box([case_x0, block_y1 - 2 * edge_r, case_z0], [case_x1, block_y1, top_z],
                [bottom_r, edge_r], [bottom_r, edge_r], top_flat = true);
        }
        translate([case_x0 - 1, rear_y - 1, case_z0 - 1]) cube([case_w + 2, block_y1 - rear_y + 2, -case_z0 + 1]);
    }
    // The front_r corners stick out of the edge_r rounding, so the hull alone would make the
    // long edges sharper towards the front; the front view keeps them edge_r.
    intersection() {
        hull() {
            rounded_box([case_x0, block_y0 - 2 * edge_r, case_z0], [case_x1, block_y1, top_z],
                [bottom_r, edge_r], [bottom_r, edge_r], top_flat = true);
            rounded_box([case_x0, block_y1 - 2 * front_r, case_z0], [case_x1, block_y1, top_z],
                [front_r, front_r], [front_r, front_r], 1);
        }
        front_extrude(block_y0 - 2 * edge_r, block_y1 + 1) front_profile();
    }
}

// Corner circle for a profile hull. flats: directions of the faces that lie on the bed when
// printed; there the arc ends in a 45 deg flat, so the edge prints without support.
module profile_corner(c, r, flats = []) translate(c) hull() {
    circle(r);
    for (d = flats) translate(d * r) rotate(atan2(d.y, d.x)) square([eps, 2 * r * (sqrt(2) - 1)], center = true);
}

// Side view (2D x = Y, y = Z): palm edge rear_r.
module side_profile() hull() {
    profile_corner([rear_y + bottom_r, case_z0 + bottom_r], bottom_r);
    profile_corner([rear_y + rear_r, top_z - rear_r], rear_r, [[0, 1]]);
    translate([block_y0 - 1, case_z0]) square([1, top_z - case_z0]);
}

// Front view (2D x = X, y = Z): long top edges edge_r, bottom edges bottom_r.
module front_profile() hull() for (x = [case_x0, case_x1]) {
    s = x == case_x0 ? 1 : -1;
    profile_corner([x + s * edge_r, top_z - edge_r], edge_r, [[0, 1]]);
    profile_corner([x + s * bottom_r, case_z0 + bottom_r], bottom_r);
}

// front_profile extruded along Y from y0 to y1.
module front_extrude(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();

// The cover part of the outer shape: rear corners as the case (bottom spheres, then cylinders,
// so they meet the floor flush), palm edge from the side view, long edges from the front view.
module cover_outer() intersection() {
    hull() {
        for (x = [case_x0, case_x1]) {
            s = x == case_x0 ? 1 : -1;
            translate([x + s * bottom_r, rear_y + bottom_r, case_z0 + bottom_r]) sphere(bottom_r);
            translate([x + s * rear_r, rear_y + rear_r, top_z - rear_r]) cylinder(r = rear_r, h = rear_r);
        }
        translate([case_x0, block_y0 - 1, case_z0]) cube([case_w, 1, top_z - case_z0]);
    }
    translate([case_x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(case_w) side_profile();
    front_extrude(rear_y, block_y0) front_profile();
}

// Profile in YZ around the hinge axis, extruded along X from x0 by len.
module hinge_extrude(x0, len) {
    translate([x0, hinge_axis[0], hinge_axis[1]]) rotate([90, 0, 90]) linear_extrude(len) children();
}

// Hinge profiles for hinge_extrude (2D x = Y, 2D y = Z).
// Case ring: top front quarter filled out to a 45 deg face (prints on the block front face).
module ring_profile() hull() {
    circle(hinge_r);
    translate([hinge_r * sqrt(2), 0]) square(eps, center = true);
}

// Pin hole in the ring, teardrop tip to -Y (up when the case prints).
module pin_hole_profile() hull() {
    circle(d = hinge_pin_d + hinge_cl);
    translate([-(hinge_pin_d + hinge_cl) / 2 * sqrt(2), 0]) square(eps, center = true);
}

// Cover hub: top filled out to a 45 deg face (prints top face down).
module hub_profile() hull() {
    circle(hinge_r);
    translate([0, hinge_r * sqrt(2)]) square(eps, center = true);
}
