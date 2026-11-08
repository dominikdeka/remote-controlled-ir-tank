// 24 mm arcade button panel holes with clip recesses: all 24.2, the panel thinned behind
// the clips to 1.0 / 1.5 / 2.0 (label). Recesses face up, as the panel inner face.
// Spacing leaves room for the nut behind the panel.

include <../lib/common.scad>
include <../lib/parts.scad>

panel_t = 3;
hole_cl = 0.2;
clip_panel_ts = [1.0, 1.5, 2.0];
pitch = btn_nut_d + 3;
panel = [len(clip_panel_ts) * pitch, pitch + 8, panel_t];

assert(btn_hole_d + 2 * btn_clip[1] < pitch, "clip recesses of neighbour holes overlap");

difference() {
    cube(panel);
    for (i = [0 : len(clip_panel_ts) - 1]) {
        translate([pitch / 2 + i * pitch, pitch / 2, panel.z]) mirror([0, 0, 1])
            btn_hole_cut(panel.z, hole_cl, clip_panel_ts[i]);
        translate([pitch / 2 + i * pitch, pitch + 3.5, panel.z]) label(str(clip_panel_ts[i]), size = 4);
    }
}
