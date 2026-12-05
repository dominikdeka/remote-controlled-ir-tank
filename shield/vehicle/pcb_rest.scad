// One PCB rest (pad without a hole, with a peg), e.g. to replace a lost one.
// The full set is pcb_standoff.scad.

include <../lib/vehicle_layout.scad>
use <pcb_standoff.scad>

translate([0, 0, pcb_standoff_h]) rotate([180, 0, 0]) pcb_rest();
