// Caps glued on the cover pin stub tips, which stick out stub_out past the left (-X) face of
// each case ring (layout in lib/controller_layout.scad). Open, the side walls leave their
// steps and the cover could slide right off the pins; a cap stops on the ring face instead.
// Fitting: cover on and pushed left (hubs on the rings), a little gel glue in the cap pocket
// only, so none runs into the ring hole, cap pushed on the stub tip from the rear. Three per
// controller, printed pocket up.

include <../lib/controller_layout.scad>

// In the hinge channel (r hinge_r + hinge_cl), with room for the cover hanging 0.2 low on the pins.
cap_d = 2 * hinge_r - 0.4;
cap_t = 3;
cap_count = 6;
// Centres the cap on the stub; as wide as the ring pin hole, which takes the stub.
pocket_d = hinge_pin_d + hinge_cl;
// Less than the tip sticks out with the hubs on the rings, so the cap stays off the ring.
pocket_depth = 0.4;
// Sideways play of the cover left with the caps on.
cap_play = stub_out + hinge_cl - pocket_depth;

assert(cap_play > 0, "cap pocket deeper than the stub tip sticks out");
assert((cap_d - pocket_d) / 2 >= wall_min - eps, "cap wall around the pocket too thin");

function cap_x0(c) = knuckle_x0(c) - stub_out + pocket_depth - cap_t;

// On the stub of the ring at c, pocket facing the ring.
module hinge_cap(c) difference() {
    hinge_extrude(cap_x0(c), cap_t) circle(d = cap_d);
    hinge_extrude(cap_x0(c) + cap_t - pocket_depth, pocket_depth + eps) circle(d = pocket_d);
}

for (i = [0 : cap_count - 1]) translate([(i % 3) * (cap_d + 4), floor(i / 3) * (cap_d + 4), 0]) rotate([0, -90, 0])
    translate([-cap_x0(hinge_x[0]), -hinge_axis[0], -hinge_axis[1]]) hinge_cap(hinge_x[0]);
