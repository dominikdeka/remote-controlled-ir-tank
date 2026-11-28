// TSOP gate fit: the TSOP seat part of the gun block (printed like the gun block, on the wall
// rear face) and three gates, printed upright like the real one.
// Notches: 1 = tab gap 0.1 thick / 0.2 wide, 2 = 0.2 / 0.2, 3 = 0.3 / 0.2.
// Push each gate down into the block: it should sit flush with no play and pull out by hand.
// Also try the real receiver pair with wires: gate out, pair and wires lift out.
// gate_tab_gap_y and gate_tab_cl_x in vehicle/gun_block.scad take the winner.

include <../lib/common.scad>
use <../vehicle/gun_block.scad>

variants = [[0.1, 0.2], [0.2, 0.2], [0.3, 0.2]];
// Seat section: [half width, length from the wall rear face].
section = [tsop_gate_box().x / 2 + 3, 18];
z0 = gun_block_wire_z() - 1.6;
notch = 1.2;

module seat_section() intersection() {
    gun_block();
    translate([-section.x, 0, z0]) cube([2 * section.x, section.y, gun_block_h() - z0]);
}

module gate(v, n) difference() {
    translate([0, 0, -tsop_gate_floor_z()]) tsop_gate(v[0], v[1]);
    h = gun_block_h() - tsop_gate_floor_z();
    for (k = [1 : n]) translate([(k - 2) * 2.5, 0, h]) cube([notch, 2 * notch, 2 * notch], center = true);
}

rotate([90, 0, 0]) translate([0, 0, -z0]) seat_section();
for (i = [0 : len(variants) - 1])
    translate([section.x + 12 + i * 20, 0, 0]) gate(variants[i], i + 1);
