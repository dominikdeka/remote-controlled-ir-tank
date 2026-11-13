// Shark head decoration, hangs on a gun block deco_hook. Symmetric, so one print fits either side.
// Frame and print orientation as in deco_bull.scad: back face on the wall (y = 0), looking +Y,
// printed back face down with no supports.

include <../lib/common.scad>
use <gun_block.scad>

bottom_z = -3.5;
top_z = 14.5;
front_y = 18;
// The mouth starts this far forward so a wall_min+ wall stays in front of the mount cavity.
mouth_y0 = 11.5;
mouth_c = [0, -0.1];
mouth_r = [4.2, 2.0];
// Rows end this far from the mouth centre line, so the open jaw shows a dark gap.
tooth_gap = 0.5;
tooth_w = 1.2;
upper_teeth_x = [for (i = [-2.5 : 1 : 2.5]) i * tooth_w];
lower_teeth_x = [for (i = [-2 : 1 : 2]) i * tooth_w];
eye = [5.3, 11.5, 4];
eye_r = 0.9;
gill_y = [3, 4.4, 5.8];
gill_w = 0.6;
// Dorsal fin in the y-z plane, rear edge on the back face so it rests on the bed.
fin = [[0, 7], [9, 7], [0, top_z]];
fin_t = 1.8;

module body() hull($fn = 48) {
    translate([-7.5, 0, bottom_z]) cube([15, 1, 12]);
    translate([0, 8, 2.5]) scale([7, 3, 5.5]) sphere(1);
    translate([0, 15, 3.5]) scale([3, 3, 2.2]) sphere(1);
    translate([0, 12.5, -2.3]) scale([4.5, 2, 1.2]) sphere(1);
}

module fin() rotate([90, 0, 90]) linear_extrude(fin_t, center = true) polygon(fin);

module tooth(x, base_z, tip_z) rotate([90, 0, 0]) translate([0, 0, -front_y - 1])
    linear_extrude(front_y + 1 - mouth_y0) polygon([[x - tooth_w / 2, base_z], [x + tooth_w / 2, base_z], [x, tip_z]]);

module teeth() {
    top = mouth_c[1] + mouth_r[1];
    bottom = mouth_c[1] - mouth_r[1];
    for (x = upper_teeth_x) tooth(x, top, mouth_c[1] + tooth_gap);
    for (x = lower_teeth_x) tooth(x, bottom, mouth_c[1] - tooth_gap);
}

module mouth() difference() {
    translate([mouth_c[0], mouth_y0, mouth_c[1]]) rotate([-90, 0, 0]) scale([mouth_r[0], mouth_r[1], 1]) cylinder(r = 1, h = front_y);
    teeth();
}

module gills() for (sx = [-1, 1], y = gill_y)
    translate([sx * 7.8 - gill_w / 2 - sx * 1.2, y - gill_w / 2, -1]) cube([gill_w + 1.2, gill_w, 6]);

module deco_shark() {
    difference() {
        intersection() {
            union() {
                body();
                fin();
            }
            translate([-20, 0, bottom_z]) cube([40, front_y, 30]);
        }
        mouth();
        for (sx = [-1, 1]) translate([sx * eye[0], eye[1], eye[2]]) sphere(eye_r);
        gills();
        deco_mount_cut();
    }
}

rotate([90, 0, 0]) deco_shark();
