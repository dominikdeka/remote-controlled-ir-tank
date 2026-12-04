// Mascot engraving on a small upright plate, printed like the controller block top (the case
// prints on the block front face, so the engraved face is vertical, head down). Check that the
// thinnest parts (tiger: the eye whites and the gaps around the whisker dots, about 0.5, the white
// fang tips and the tapered stripe tips) come out before printing the case.

include <../lib/common.scad>
use <../lib/controller_mascots.scad>

name = "tiger";
// As in controller/case.scad.
mark_depth = 0.6;
margin = 2;
plate_t = 4;

size = mascot_size(name) + [2 * margin, 2 * margin];

difference() {
    cube([size.x, plate_t, size.y]);
    translate([size.x / 2, 0, size.y / 2]) rotate([90, 0, 0]) translate([0, 0, -mark_depth])
        linear_extrude(mark_depth + eps) rotate(180) mascot_mark(name);
}
