#!/usr/bin/env bash
# Renders a decoration from shield/build/vehicle/<part>.stl (print orientation; make it first):
# front, side, 3/4 and top at one fixed scale (so heads compare), the print orientation on a bed,
# and a head on each gun block hook. Writes <out>/<part>_views.png and <out>/<part>_checks.png.
# Usage: render_views.sh deco_rhino /tmp/.../scratchpad
set -euo pipefail
part=$1
out=$2
shield=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)/shield
stl=$shield/build/vehicle/$part.stl
[ -f "$stl" ] || { echo "missing $stl: run make build/vehicle/$part.stl in shield/"; exit 1; }
mkdir -p "$out"
cd "$out"

# The STL holds two copies; the views use one, built from the part's module (OpenSCAD cannot cut
# the exported STL: on re-import CGAL calls it "not closed").
cat > "${part}_one.scad" <<EOF
use <$shield/vehicle/$part.scad>
rotate([90, 0, 0]) $part();
EOF
openscad -o "${part}_one.stl" "${part}_one.scad" 2>/dev/null
one=$out/${part}_one.stl
cat > "${part}_deco.scad" <<EOF
color("SandyBrown") rotate([-90, 0, 0]) import("$one", convexity = 10);
EOF
cat > "${part}_print.scad" <<EOF
color("SandyBrown") import("$stl", convexity = 10);
%translate([-40, -25, -0.5]) cube([80, 35, 0.5]);
EOF
cat > "${part}_fit.scad" <<EOF
use <$shield/vehicle/gun_block.scad>
color("SlateGray") gun_block();
for (h = gun_block_deco_hooks()) translate(h) color("SandyBrown") rotate([-90, 0, 0]) import("$one", convexity = 10);
EOF

o="--imgsize=700,700 --colorscheme=Tomorrow"
c=0,12,7
openscad $o --projection=o --camera=$c,90,0,180,120 -o "${part}_front.png" "${part}_deco.scad" 2>/dev/null
openscad $o --projection=o --camera=$c,90,0,90,120 -o "${part}_side.png" "${part}_deco.scad" 2>/dev/null
openscad $o --projection=p --camera=$c,70,0,140,95 -o "${part}_34.png" "${part}_deco.scad" 2>/dev/null
openscad $o --projection=o --camera=$c,0,0,0,120 -o "${part}_top.png" "${part}_deco.scad" 2>/dev/null
openscad $o --projection=o --camera=0,-6,12,90,0,90,110 -o "${part}_print_side.png" "${part}_print.scad" 2>/dev/null
openscad $o --projection=p --camera=0,-6,12,60,0,30,140 -o "${part}_print_34.png" "${part}_print.scad" 2>/dev/null
f="--imgsize=1000,800 --colorscheme=Tomorrow --viewall --autocenter"
openscad $f --camera=0,0,0,60,0,150,0 -o "${part}_fit_34.png" "${part}_fit.scad" 2>/dev/null
openscad $f --projection=o --camera=0,0,0,0,0,0,0 -o "${part}_fit_top.png" "${part}_fit.scad" 2>/dev/null

montage -label '%t' "${part}_front.png" "${part}_side.png" "${part}_34.png" "${part}_top.png" \
    -tile 4x1 -geometry 450x450+2+2 "${part}_views.png"
montage -label '%t' "${part}_print_side.png" "${part}_print_34.png" "${part}_fit_34.png" "${part}_fit_top.png" \
    -tile 4x1 -geometry 450x450+2+2 "${part}_checks.png"
echo "$out/${part}_views.png"
echo "$out/${part}_checks.png"
