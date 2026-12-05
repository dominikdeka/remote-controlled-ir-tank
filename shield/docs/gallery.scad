// One decoration head or one controller mascot, for the README pictures (make docs).

use <../vehicle/deco_bull.scad>
use <../vehicle/deco_shark.scad>
use <../vehicle/deco_tiger.scad>
use <../vehicle/deco_rhino.scad>
use <../vehicle/deco_eagle.scad>
use <../lib/controller_mascots.scad>
include <../lib/common.scad>

what = "head";
name = "rhino";

if (what == "head") {
    if (name == "bull") deco_bull();
    else if (name == "shark") deco_shark();
    else if (name == "tiger") deco_tiger();
    else if (name == "rhino") deco_rhino();
    else if (name == "eagle") deco_eagle();
}
if (what == "mascot") {
    color("black") linear_extrude(0.6) mascot_mark(name);
    // the block top flat is 22.5 deep
    color("burlywood") translate([-14, -11.25, -1]) cube([28, 22.5, 1]);
}
