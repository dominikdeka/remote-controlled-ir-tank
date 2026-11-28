// Barrel precision test set: same bore and wall, three lengths, one cap each.
// Straight bore, LED at the rear: the barrel before the funnel.
// Compare hit precision at distance on the real vehicle.

use <../vehicle/barrel.scad>

lengths = [50, 60, 70];
od = 14;

for (i = [0 : len(lengths) - 1]) translate([i * (od + 6), 0, 0]) {
    barrel(len = lengths[i], od = od, led_depth = 0, muzzle_d = 5);
    translate([0, od + 4, 0]) barrel_cap(h = barrel_cap_h(0));
}
