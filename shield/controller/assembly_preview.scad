// Controller preview: case, cover, PCB and bought parts. Not a printable part.
// Coordinates: see lib/controller_layout.scad.

include <../lib/controller_layout.scad>
use <case.scad>
use <cover.scad>
use <joystick_sleeve.scad>
use <hinge_cap.scad>

joystick = pcb_part(pcb_controller_parts, "U$1");
show_cover = true;
// Cover open angle, up to about 105 on a table.
cover_angle = 0;

color("tan", 0.8) controller_case();
if (show_cover)
    translate([0, hinge_axis[0], hinge_axis[1]]) rotate([cover_angle, 0, 0]) translate([0, -hinge_axis[0], -hinge_axis[1]]) {
        color("peru", 0.6) controller_cover();
        for (c = hinge_x) color("white") hinge_cap(c);
    }

translate([0, 0, pcb_standoff_h]) pcb_ghost(pcb_controller_outline, pcb_controller_holes, pcb_controller_parts);

for (p = joystick_holes) color("white") translate([p.x, p.y, pcb_top_z]) joystick_sleeve();

color("black") translate([joystick[3], joystick[4], pcb_top_z + joystick_lift]) {
    cylinder(d = 4, h = joystick_cap_top);
    translate([0, 0, joystick_cap_top - joystick_cap_h]) cylinder(d = joystick_cap_d, h = joystick_cap_h);
}

for (b = controller_case_buttons()) translate(b) rotate([-90, 0, 0]) arcade_button_ghost();
