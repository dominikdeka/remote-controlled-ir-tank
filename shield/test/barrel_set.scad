// Barrel precision test set: same bore and wall, three lengths. No caps: use the one
// from test/led_seat.
// Compare hit precision at distance on the real vehicle.

use <../vehicle/barrel.scad>

lengths = [50, 60, 70];
od = 14;

for (i = [0 : len(lengths) - 1]) translate([i * (od + 6), 0, 0]) barrel(len = lengths[i], od = od);
