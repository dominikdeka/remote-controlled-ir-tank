// Eagle head decoration, hangs on a gun block deco_hook. Printed back face (the cut behind the
// nape) down. Made from the user's Eagles_wall_art_Large_RTP_V2.stl, a wall plaque: back on z = 0,
// the head looks out along +Z and a bit down. 3 non-manifold edges were split apart and the holes
// closed (OpenSCAD said "mesh is not closed"), saved as deco_eagle_src.stl. Not in the repo, see
// .gitignore: licence unknown.
// The plaque is turned so the face points -Y and the head's symmetry plane (136.5 deg in the source
// XY plane) is x = const, then raised, cut behind the nape and scaled. Mount on the back
// (lib/deco_head.scad).

use <../lib/deco_head.scad>

src = "deco_eagle_src.stl";
up_angle = 136.5;
// Looking down, the beak hook tip curled back towards the wall: a floating island in the print.
tilt = 30;
tilt_pivot = [0, -50, 0];
// At 30 deg the tip still curls back a little; it is cut flat below this [y, z] (source units).
beak_trim = [-170, -20];

module eagle_src() difference() {
    translate(tilt_pivot) rotate([-tilt, 0, 0]) translate(-tilt_pivot)
        rotate([90, 0, 0]) rotate([0, 0, 90 - up_angle]) import(src, convexity = 10);
    translate([0, -1000, -1000]) cube([1000, 1000 + beak_trim[0], 1000 + beak_trim[1]]);
}

module deco_eagle() deco_head()
    cut_head(back_y = -30, centre_x = 180.83, low_z = -32, head_scale = 0.16, bottom_z = -4) eagle_src();

rotate([90, 0, 0]) deco_eagle();
