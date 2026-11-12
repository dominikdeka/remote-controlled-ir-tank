// Wide-beam barrel test: LED at the rear but led_depth deeper, bore opening into a funnel
// towards the muzzle. Three lengths, one longer cap each. Same print orientation as
// vehicle/barrel.scad (muzzle on the bed).

use <../vehicle/barrel.scad>
include <../lib/common.scad>
include <../lib/parts.scad>

lengths = [40, 45, 50];
led_depth = 5;
od = barrel_od();
muzzle_d = od - 2 * wall_min;
cap_h = barrel_cap_h(led_depth);
bore_d = 5;

for (i = [0 : len(lengths) - 1]) translate([i * (od + 6), 0, 0]) {
    l = lengths[i];
    // Distance from the dome tip to the muzzle, and a rough beam limit for a ray from the tip.
    tip = l - cap_h - led_h;
    echo(len = l, tip_to_muzzle = tip, funnel_half_angle = atan((muzzle_d - bore_d) / 2 / tip),
         beam_half_angle = atan(muzzle_d / 2 / tip));
    barrel(len = l, od = od, led_depth = led_depth, muzzle_d = muzzle_d);
    translate([0, od + 4, 0]) barrel_cap(h = cap_h);
}
