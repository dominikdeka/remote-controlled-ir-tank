// Writes a cut, turned and scaled head (cut_head in lib/deco_head.scad) as an STL, for a deco
// part that imports it. Rhino (Rhino.stl, not in the repo):
//   openscad -D 'src="/path/Rhino.stl"' -o vehicle/deco_rhino_head.stl tools/cut_head.scad
// Tiger: make heads (values in the Makefile).
// Re-import of an exported head can fail in CGAL on very detailed models (the old tiger); those deco
// parts call cut_head on the source directly.

use <../lib/deco_head.scad>

src = "";
// Turns the source into the cut_head frame (head towards -Y, +Z up) first.
src_turn = [0, 0, 0];
back_y = 100;
cut_z = -1000;
centre_x = 125.3;
low_z = 10.4;
head_scale = 0.528;
bottom_z = -9;

cut_head(back_y, centre_x, low_z, head_scale, bottom_z, cut_z) rotate(src_turn) import(src, convexity = 10);
