// Tiger head decoration, hangs on a gun block deco_hook. Printed back face (the cut through the
// neck) down. Symmetric and looking straight ahead, so one print fits either side.
// deco_tiger_head.stl is made by `make heads` (tools/cut_head.scad) from deco_tiger_trellis.stl,
// a bust that TRELLIS v1 (Hugging Face Space trellis-community/TRELLIS, MIT) generated from the
// user's AI picture lib/tiger_clay.jpg. Only turned (its +Y up to +Z), cut behind the nape and
// scaled. Mount and neck: lib/deco_head.scad.
// Overhangs at the backs of the ears and the cheek fur. The model's stripe grooves are under 0.15
// deep and the upper fangs 0.2-0.4 thick: neither prints.

use <../lib/deco_head.scad>

module deco_tiger() deco_head() import("deco_tiger_head.stl", convexity = 10);

// Two copies: one for each side of the wall.
for (x = [-17.5, 17.5]) translate([x, 0, 0]) rotate([90, 0, 0]) deco_tiger();
