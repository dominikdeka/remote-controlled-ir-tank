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
// The head is stretched from its bottom and back: wider by widen on each side, taller by taller,
// and longer in the same ratio as taller, so it stays slim. The fin moves up and gets longer.
// The mount stays as it is.
head_w = 15;
head_h = 12;
widen = 2;
taller = 3;
head_scale = [(head_w + 2 * widen) / head_w, (head_h + taller) / head_h, (head_h + taller) / head_h];
// Decoration length limit (user).
max_len = 25;

module body() hull($fn = 48) {
    translate([-head_w / 2, 0, bottom_z]) cube([head_w, 1, head_h]);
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

// Slits from gill_x outwards, mirrored for the left side.
gill_x = 6.3;

module gills() for (sx = [-1, 1], y = gill_y) mirror([sx < 0 ? 1 : 0, 0, 0])
    translate([gill_x, y - gill_w / 2, -1]) cube([4, gill_w, 6]);

module stretched() translate([0, 0, bottom_z]) scale(head_scale) translate([0, 0, -bottom_z]) children();

module deco_shark() {
    difference() {
        intersection() {
            union() {
                stretched() body();
                translate([0, 0, taller]) scale([1, head_scale.y, 1]) fin();
            }
            translate([-20, 0, bottom_z]) cube([40, front_y * head_scale.y, 30]);
        }
        stretched() {
            mouth();
            for (sx = [-1, 1]) translate([sx * eye[0], eye[1], eye[2]]) sphere(eye_r);
            gills();
        }
        deco_mount_cut();
    }
}

assert(front_y * head_scale.y <= max_len, "shark longer than the decoration limit");

// Two copies: one for each side of the wall.
for (x = [-17.5, 17.5]) translate([x, 0, 0]) rotate([90, 0, 0]) deco_shark();
