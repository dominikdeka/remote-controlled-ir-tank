// IR gun barrel: thick-wall tube, LED seated coaxially at the rear, held by a rear cap.
// Modeled in print orientation: axis on Z, muzzle on the bed at z = 0, rear at z = len.
// The LED goes in from the rear, its flange stops on a step, and the cap presses it there.
// Wide beam: the longest version from test/barrel_funnel (user choice), the LED set deeper and
// the bore in front of it opening into a funnel to the muzzle.

include <../lib/common.scad>
include <../lib/parts.scad>

barrel_len = 50;
barrel_bore_d = 5.0;
barrel_od = 14;
barrel_led_depth = 5;
barrel_muzzle_d = barrel_od - 2 * wall_min;
barrel_cap_d = 9;
barrel_cap_h = 3;
barrel_wire_slot = [4.0, 2.0];
// From test/led_seat (one notch).
led_seat_cl = 0.1;

function barrel_od() = barrel_od;
function barrel_len() = barrel_len;
function barrel_cap_h(led_depth = barrel_led_depth) = barrel_cap_h + led_depth;

// Longer than the LED body so the flange, not the dome, is the stop.
led_seat_len = led_h - led_flange_h + 0.5;

// led_depth moves the LED forward; the cap grows by the same length to reach the flange.
// muzzle_d > bore_d turns the bore in front of the LED into a funnel opening to the muzzle.
module barrel(len = barrel_len, bore_d = barrel_bore_d, od = barrel_od, seat_cl = led_seat_cl,
              led_depth = barrel_led_depth, muzzle_d = barrel_muzzle_d) {
    cap_h = barrel_cap_h(led_depth);
    assert(od - barrel_cap_d >= 2 * wall_min, "barrel wall around the cap is too thin");
    assert(od - muzzle_d >= 2 * wall_min - eps, "barrel wall at the muzzle is too thin");
    assert(len > cap_h + led_flange_h + led_seat_len + 5, "barrel too short for the LED seat");
    difference() {
        cylinder(d = od, h = len);
        barrel_bore(len, bore_d, seat_cl, cap_h, muzzle_d);
    }
}

// Kept separate so baffles or a muzzle aperture can be added here later.
module barrel_bore(len, bore_d, seat_cl, cap_h, muzzle_d) {
    flange_z = len - cap_h - led_flange_h;
    seat_z = flange_z - led_seat_len;
    hole(bore_d, len, cl = 0);
    translate([0, 0, -eps]) cylinder(d1 = muzzle_d, d2 = bore_d, h = seat_z + 2 * eps);
    translate([0, 0, seat_z]) cylinder(d = led_d + seat_cl, h = led_seat_len + eps);
    translate([0, 0, flange_z]) cylinder(d = led_flange_d + seat_cl, h = led_flange_h + eps);
    translate([0, 0, len - cap_h]) cylinder(d = barrel_cap_d + clearance, h = cap_h + eps);
}

// Printed flat side down; that face presses on the LED flange.
module barrel_cap(h = barrel_cap_h()) {
    difference() {
        cylinder(d = barrel_cap_d, h = h);
        translate([0, 0, h / 2])
            cube([barrel_wire_slot.x, barrel_wire_slot.y, h + 1], center = true);
    }
}

barrel();
translate([barrel_od + 5, 0, 0]) barrel_cap();
