// TSOP gate: removable rear part of the TSOP seat in the gun block (see tsop_gate in
// gun_block.scad). Pull it up to lift the receivers out with their wires soldered.
// Printed upright, so every face is vertical or flat.

use <gun_block.scad>

translate([0, 0, -tsop_gate_floor_z()]) tsop_gate();
