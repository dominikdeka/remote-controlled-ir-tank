// Rhino head decoration, hangs on a gun block deco_hook. Printed back face (the neck cut) down.
// deco_rhino_head.stl is the head of the user's Rhino.stl (not in the repo), only cut at the neck,
// turned and scaled by tools/cut_head.scad (command there). Mount and neck: lib/deco_head.scad.
// Unlike the CSG heads it has small overhangs (ears, horn tip).

use <../lib/deco_head.scad>

module deco_rhino() deco_head() import("deco_rhino_head.stl", convexity = 10);

rotate([90, 0, 0]) deco_rhino();
