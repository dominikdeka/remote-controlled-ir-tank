// Writes a cut, turned and scaled head (cut_head in lib/deco_head.scad) as an STL, for a deco
// part that imports it. All model heads come from make heads (values in the Makefile). Very
// detailed models can fail in CGAL when the exported head is imported again; such a part would
// have to call cut_head on the source directly.

use <../lib/deco_head.scad>

src = "";
// Turns the source into the cut_head frame (head towards -Y, +Z up) first.
src_turn = [0, 0, 0];
back_y = 0;
cut_z = -1000;
centre_x = 0;
low_z = 0;
head_scale = 1;
bottom_z = -3.5;

cut_head(back_y, centre_x, low_z, head_scale, bottom_z, cut_z) rotate(src_turn) import(src, convexity = 10);
