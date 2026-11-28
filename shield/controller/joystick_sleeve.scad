// Sleeves between the controller PCB and the joystick module, which sits on a pin header
// joystick_lift above the PCB (layout in lib/controller_layout.scad). Two, at the module holes on
// the button side; M3 x joystick_screw_len from the module top. Printed standing.

include <../lib/controller_layout.scad>

module joystick_sleeve() difference() {
    cylinder(d = joystick_sleeve_d, h = joystick_lift);
    hole(m3_d, joystick_lift, m3_cl);
}

for (i = [0, 1]) translate([i * (joystick_sleeve_d + 4), 0, 0]) joystick_sleeve();
