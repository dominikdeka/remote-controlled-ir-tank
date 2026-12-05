// Eagle head decoration, hangs on a gun block deco_hook. Printed back face (the cut through the
// neck) down. Symmetric and looking straight ahead, so one print fits either side.
// deco_eagle_head.stl is made by `make heads` (tools/cut_head.scad) from deco_eagle_trellis.stl,
// a bust that TRELLIS v1 (Hugging Face Space trellis-community/TRELLIS, MIT) generated from the
// user's AI picture lib/eagle_clay.jpg (one hole at the back of the neck filled, so the mesh is
// closed). Only turned (its +Y up to +Z), cut through the feather ruff, flat under it, and scaled.
// Mount and neck: lib/deco_head.scad. Small overhangs at the outer ruff feathers and the beak hook tip.

use <../lib/deco_head.scad>

module deco_eagle() deco_head() import("deco_eagle_head.stl", convexity = 10);

// Two copies: one for each side of the wall.
for (x = [-17.5, 17.5]) translate([x, 0, 0]) rotate([90, 0, 0]) deco_eagle();
