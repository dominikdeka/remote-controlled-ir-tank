// Tiger head decoration, hangs on a gun block deco_hook. Printed back face (the cut behind the
// nape) down. Made from the user's tigerbust.3mf, simplified in Bambu Studio to about 100k faces
// and exported as deco_tiger_src.stl (Bambu scaled it 1.8x and moved it onto the bed; the cut
// values below are in that frame). Not in the repo, see .gitignore: the model's licence does not
// allow sharing. The full 889k-face mesh runs CGAL out of memory.
// The head is cut under the jaw and behind the ears, turned and scaled; the bust and its bottom
// mount are dropped and the bits of the shoulders left beside the jaw trimmed off. The mount is
// on the back (lib/deco_head.scad).

use <../lib/deco_head.scad>

src = "deco_tiger_src.stl";
// Shoulder bits beside the jaw: removed outside +-trim_x below trim_z.
trim_x = 8.5;
trim_z = 1;

module deco_tiger() deco_head() difference() {
    cut_head(back_y = 135, centre_x = 86.4, low_z = 70.8, head_scale = 0.1944, bottom_z = -3.5, cut_z = 70.8)
        import(src, convexity = 10);
    for (sx = [-1, 1]) translate([sx > 0 ? trim_x : -trim_x - 20, -1, -10]) cube([20, 30, 10 + trim_z]);
}

rotate([90, 0, 0]) deco_tiger();
