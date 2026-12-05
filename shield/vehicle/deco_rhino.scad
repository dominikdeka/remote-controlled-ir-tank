// Rhino head decoration, hangs on a gun block deco_hook. Printed back face (the cut through the
// neck) down. Symmetric and looking straight ahead, so one print fits either side.
// deco_rhino_head.stl is made by `make heads` (tools/cut_head.scad) from deco_rhino_trellis.stl,
// a bust that TRELLIS v1 (Hugging Face Space trellis-community/TRELLIS, MIT) generated from the
// user's AI picture lib/rhino_clay.jpg (one stray triangle removed, so the mesh is closed). Only
// turned (its +Y up to +Z), cut behind the ears and scaled. Mount and neck: lib/deco_head.scad.
// Overhangs at the backs of the ears and at the horn tip, which prints sideways, 0.4-0.8 thick.

use <../lib/deco_head.scad>

module deco_rhino() deco_head() import("deco_rhino_head.stl", convexity = 10);

// Two copies: one for each side of the wall.
for (x = [-17.5, 17.5]) translate([x, 0, 0]) rotate([90, 0, 0]) deco_rhino();
