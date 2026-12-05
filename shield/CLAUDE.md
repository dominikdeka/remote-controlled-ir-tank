# shield/ - CAD rules

3D-printable bodies for the vehicle and the controller, in plain OpenSCAD (no BOSL2).

## Hard constraint

- The bodies must fit the existing PCBs, parts and firmware as they are. PCB and firmware changes are out of scope.
- Do not edit `eagle/*`, `kicad/*` or `arduino/*` from here.
- Optional upgrades live in `../docs/hardware-upgrades.md`. Do not design around them. Where an upgrade changes a part shape (TSOP38238 vs TSOP1730), keep only a seat parameter.

## Layout

- `lib/vehicle_layout.scad`: vehicle layout values (plate, axle, caster, gun block position) shared by the vehicle parts and the preview.
- `lib/controller_layout.scad`: controller sizes, the pair (`pair_no`, `pair_mascot`) and the one outer shape that the case and the cover are cut from, so their joints are flush.
- `lib/controller_mascots.scad`: mascot drawings for the block top, all drawn in code with the same parts (outlines and [x, y, r] chains, 0.8 lines). The tiger and the rhino were drawn after the user's AI-generated emblems (not kept). A picture goes into this public repo only if its licence allows it.
- `lib/common.scad`: print parameters, tolerances, fasteners, helper modules (`hole`, `nut_trap`, `teardrop`, `label`, `pcb_part`).
- `lib/parts.scad`: off-the-shelf part sizes, derived values (`caster_spacer_h`), ghost models, `pcb_ghost`.
- `lib/pcb_vehicle.scad`, `lib/pcb_controller.scad`: **generated** by `tools/kicad2scad.py` from `../kicad/*/*.kicad_pcb`. Never edit by hand; run `make pcb`.
- `lib/deco_head.scad`: decorations made from an animal model: `cut_head` (cut, turn, scale only) and `deco_head` (mount on the back, neck thickened to hide the mount block).
- `vehicle/deco_tiger_trellis.stl`, `vehicle/deco_rhino_trellis.stl`, `vehicle/deco_eagle_trellis.stl`: busts that TRELLIS v1 (Hugging Face Space trellis-community/TRELLIS, MIT) made from `lib/tiger_clay.jpg`, `lib/rhino_clay.jpg` and `lib/eagle_clay.jpg` (the user's AI-generated pictures, free to publish). `vehicle/deco_tiger_head.stl`, `vehicle/deco_rhino_head.stl` and `vehicle/deco_eagle_head.stl` are **generated** from them by `make heads` (`tools/cut_head.scad`).
- Model heads have overhangs (ears, horn tip, the tiger's cheek fur); the CSG heads have none.
- `vehicle/`, `controller/`: one part per file. `assembly_preview.scad` files are previews, not printable.
- `test/`: small fit-test coupons, printed before any full body.
- `docs/measurements.md`: every part size with its source and status.
- `docs/images/`: README pictures, **generated** by `make docs` (with `docs/gallery.scad`); in the repo, unlike `build/`.

## Source of truth

| Data | Source |
|---|---|
| PCB outline, mounting holes, part positions, footprint boxes | `kicad/*/*.kicad_pcb` via `make pcb` |
| Off-the-shelf part sizes, with source and status | `docs/measurements.md` (copied into `lib/parts.scad`; change both together) |
| Print and fastener values | `lib/common.scad` (nut sizes also listed in `docs/measurements.md`) |
| Part heights above the PCB | `pcb_part_heights` in `lib/parts.scad` (guesses, see measurements) |

Values tagged drawing, nominal or guess in `docs/measurements.md` are unverified. Do not treat them as final. Say so when a design depends on one.

## Units and axes

- Units mm.
- Origin: lower-left corner of the PCB outline, KiCad Y flipped so +Y is up. Positions match the old Eagle coordinates minus the outline corner.
- +X right, +Y front, +Z up. Vehicle front (+Y) = gun side, NRF24 and 7-segment display; rear = 18650 holder and drive wheels.
- z = 0 is the top of the base plate; the PCB bottom sits at `pcb_standoff_h`.
- Body parts are modeled in assembly orientation; the file's top-level call places the part in print orientation. Test coupons are modeled in print orientation directly.
- Each part file defines a module and calls it once at the end. Other files load it with `use <...>`, which skips that call.

## Print constraints

- Bambu Lab A1 mini: bed 180 x 180 x 180, 0.4 mm nozzle. Filament: Bambu PETG HF Black (all parts are printed with it).
- No supports: flat bottom face, overhangs at 45 deg or less, horizontal holes as `teardrop()`.
- Min wall 1.6 (`wall_min`).
- Holes and press fits: `clearance` (+0.2 on the diameter) until the test prints say otherwise. M3 holes and nut traps use `m3_cl` (0.3) and `m3_nut_cl` (0.4), from `test/m3_fit`.
- Screws are M3 (the user's screws are labelled M3). PCB and gun block mounting: M3 screws from the top, nuts in hex traps (`nut_trap`) in the base plate bottom, with `nut_roof` of plate left above the nut. The gun block has only two screws; two L hooks under its flange go through plate slots and lock by sliding the block back (`flange_hook`, play from `test/flange_hook`). A third hook at the front (`front_hook`, user) is a T under the block in a keyhole slot, its head in a closed pocket in the caster spacer, hidden; the same slide puts its head wings under the plate. A foot pointing back would hang in the air when the block prints on its wall rear face, so the head points sideways and the hook rear face is 45 deg. PCB standoffs (sleeves at the holes, pegged rests at the other two corners) are separate parts on the vehicle, because the plate prints top face down; on the controller they are part of the case. No heat-set inserts.
- Caster: self-tapping screws from below into 2 mm pilot holes, 10 deep, in the spacer (the gun block covers the top). A thin ring slit around each hole makes the slicer print solid walls there.

## Barrel and gun block (top priority)

- The barrel is the most important part. IR may leave only through the muzzle. Its beam is wide: the bore opens into a funnel to the muzzle (the 50 mm version from `test/barrel_funnel`, user choice).
- Any change to the gun block must keep the barrel coaxial with the LED seat, its axis parallel to the ground and to the vehicle centre line, and the receivers close to barrel height.
- The barrel is a separate part that slides into the gun block from the front and is held by friction (`barrel_fit_cl`). Its rear end (LED, cap) is flush with the wall rear face; the muzzle sticks out of the block front.
- The LED must stay replaceable from the rear, with a wire path to the PCB.
- The two receivers stay glued back to back on top of the block, as on the prototype: one lens forward, one backward. They sink into a pocket to sit lower; their legs go straight down (bending them backward does not work back to back), shortened to stay above the barrel; the wires run in a channel above the barrel and leave through the wall rear face, towards the PCB.
- The rear part of the TSOP seat is a separate gate (`tsop_gate`, tabs in side slots like `deco_hook`). Pulled up, it opens the seat and the wire channel, so the receivers come out without desoldering.
- Bore and length are parameters. Baffles or a muzzle aperture go into `barrel_bore()` in `vehicle/barrel.scad`.
- Many filaments, even black, pass 940 nm IR through thin walls. Fallback (foil/tape outside, metal tube insert) is not designed yet.

## Design intent from the prototype

Photos and estimates: `docs/photos/`, "Prototype reference" in `docs/measurements.md`.

- Vehicle: plate max 180 long (the bed); the barrel sticks out in front and does not count. Plate level, barrel parallel to the floor (caster spacer from `caster_spacer_h`).
- Gun block: front face leans back (raked, "aggressive" look). Keep it. 40 high, with a flat top long enough for the TSOP pair. As wide as the caster spacer.
- Nose: the gun block on top and the caster spacer below both end at the plate front edge, so in side view they form a nose.
- Wall: the rear part of the gun block, one piece with it, full plate width, sides sloping down (not a rectangle).
- Decorations (bull, shark, rhino, tiger, eagle heads): one per side on the wall front face, about 20 wide and 21 high, at most 25 long (out from the wall), centred on the wall wing. Each decoration STL holds two copies, 35 apart, one for each side. Each has a flat tab on its back that drops into a pocket on the wall (`deco_hook`, straight walls, tight fit from `test/deco_hook`), so it can be swapped. It floats above the flange and the screw head; lift it off to reach the screw.
- Tiger decoration (user: a realistic head from an AI mesh; the CSG tiger looked blobby): the TRELLIS bust only turned (its +Y up to +Z; the mirror fit found no yaw or roll), cut through the neck so the model's own nape hides the mount (a cut nearer the head left the mount core showing as a flat-sided box), scaled 29.5. 20.2 wide, 22.3 high (top 17.5; the throat reaches -4.8 in the 45 deg step), 23.6 long. The model's stripe grooves are under 0.15 deep, too shallow to print; no stripes are engraved (user: the shape alone). Upper fangs 0.2-0.4 thick (too thin to print), cheek fur and ear tips 0.5-0.8. Overhangs besides the mount bridge: about 96 mm2, mostly the backs of the cheek fur and the ears, 8-12 above the bed (rhino 37, eagle 18). Printed without supports: looks good (user).
- Rhino decoration (user: the same technique as the tiger, replacing the head of `Rhino.stl`, licence unknown): the TRELLIS bust only turned (no yaw or roll), cut 0.12 behind the ears, scaled 40. Its height limits the scale: 17.7 wide, 22.3 high (top 17.5, the jaw down to -4.8), 24.8 long. Ear walls 1.0-1.2, tips 0.6-0.8. The horn tip prints sideways (3 mm, 0.4-0.8 thick). Overhangs besides the mount bridge: about 38 mm2, the backs of the ears (4-6 above the bed) and the horn tip. Printed: fits (user).
- Eagle decoration (the same technique as the tiger; replaces the head cut from the user's wall plaque, licence unknown): the TRELLIS bust (one hole at the back of the neck filled) only turned (no yaw or roll), cut through the feather ruff 0.22 behind the crown, so the ruff hides the mount, and flat under the ruff (`cut_z`; without it the throat hung down to -9 in the 45 deg step, 27 high), scaled 42. 20.4 wide, 22.3 high (top 17.5, the throat down to -4.8), 24.9 long. Beak 1.9 thick 1 mm from its tip, 1.4 at 0.4. The outer ruff feather edges 0.7-1.5, their tips and the last 0.5 of the beak hook under 0.4. Overhangs besides the mount bridge: about 18 mm2, the outer ruff feathers (2-10 above the bed) and the beak hook tip. Printed: fits (user).
- Caster spacer: as long and as wide as the gun block base, front face raked, leaning back going down, as on the prototype.
- Base plate: full width under the PCB, then a nose tapering to a flat front as wide as the gun block.
- TT motors: gearbox and shaft at the rear, motor can forward. Mount wall inboard of the motor, nuts on the inboard face, screws through the 2 holes near the motor end.
- Controller: two parts. Case (floor + button block), printed on the block front face. Button block on the PCB +Y edge (24 deep, open at the rear: the user bends the button contacts, so the 33 deep buttons need 10 less), buttons 60 apart on its front face; the panel is thinned behind the button snap clips (`btn_hole_cut`). Block top 26.5 above the PCB top (lid 3 above the measured battery holder, user). Solid floor, as thin as an M3 x 10 PCB screw allows (7); nuts in closed hex tunnels from the bottom. The joystick module sits on a pin header 10 above the PCB (user), on two printed sleeves (`joystick_sleeve`) at its holes on the button side; M3 x 20 through module, sleeve and PCB into floor nuts, with standoffs like H1/H2. Cover (palm rest + lid + side walls, one piece, printed top face down) is a flap over the PCB: lid flush with the block top, side walls outside the PCB with 1 play (case 106 wide; the first print left 0.5 less). Hinge at the floor rear edge: three rings on the case, hubs with pin stubs on the cover; it goes on open, shifted sideways, and slides in. Closed, each side wall runs on 2 below the floor top, its full thickness, into a step along the floor side edge as wide as the wall (user: one thick step bears better; the 1 mm lips of the first covers slid off their step outwards; nothing shifted inwards, so nothing can catch on the PCB): no sideways move, so the stubs stay in. Open, the walls leave the steps and the cover slid off the pins (user); three caps (`hinge_cap`, user idea) glued on the stub tips, which stick out `stub_out` left of the rings, stop it on the ring faces. A half-round finger notch (10 wide) in the right wall bottom edge near the front, for opening (user). Triangles (legs 7 from the inner faces, 2 thick, user) join the lid and the side walls at the cover front end, clear of the Nano and the radio. Nothing latches it: in use the hand holding the controller keeps it shut (user). The cover bottom rises to `close_gap` at the axis, so it rests on the side wall front ends, not near the hinge (a contact near the axis lifted the first print 5 at the front). No front wall on the cover: button wires run from the block to the PCB there. Lid hole only for the joystick: 31 wide (user: the tilted stick must not touch it), open to the lid front edge (U, user), so opening does not touch the 20 cap, which sits above the lid; shifted 1 left of the Eagle joystick position (user, after measuring and two corrections). No LED hole (user); switch, reset, USB, battery and LED are reached by opening it. Markings engraved 0.6 deep: the pair mascot (`pair_mascot`, `lib/controller_mascots.scad`) in the middle of the block top. Bull: line drawing (style of the user's mascot picture: shield head, thick horns out from the top corners curling up to points, ears under them, V brows, angry eyes, nose with nostrils and a big ring; 22.4 x 20.6, fills the 22.5 deep flat), horns to the front. Eagle (user, second controller): head in profile, beak to the right, angry brow, jagged neck, 24.7 x 20.4. Shark (user: head only, after the user's cartoon without the pectoral fin): head in profile, snout to the right, tall dorsal fin, wide open mouth with big teeth, angry brow, eye, nostril, three gills, convex cut at the back, 23.8 x 19.3. Tiger (user, pair 2): drawn in code like the others (user: technically the same, lines rather than a relief), after the user's second AI-generated emblem (it replaced the first tiger): front view, pointed ears with filled insides, fur tufts at the cheeks and the jaw, an inner cheek line with three stripe wedges, three forehead stripes, V brows with flicks at the inner eye corners, eyes with pupils, nose, whisker pads with three dots, roaring mouth with two upper and two lower fangs and the front teeth; 20.7 x 20.5. Against the emblem: a smaller pupil and a lower lid a little lower, three corner flicks instead of four, no stub on the inner ear tip, so the gaps stay 0.5 or more. `test/mascot_mark` and the case printed fine (user). Rhino (user, pair 3, the same technique): drawn after the user's AI-generated emblem (not kept), profile, horn to the right: head outline with the near ear and its filled inside, the far ear filled, a small and a big horn with solid tips (their insides got narrower than 0.5), ear base curls, angry brow, eye with pupil, fold under the eye, nostril, mouth, cheek fold, three neck folds; 24.2 x 20.3. Gaps 0.5 or more except where two lines meet at an acute angle; `test/mascot_mark` and the case printed fine (user). The pair number (`pair_no` in `lib/controller_layout.scad`, user: "0" bull, "1" eagle, "2" tiger, "3" rhino, "4" shark; the same number is `veh_no` in both sketches of the pair) is on both cover side walls, 0.4 deep so 1.6 of the 2 mm wall stays. Held in the hand: palm edges rounded 8, long edges 5 (`edge_r`), front face 2.5 (bezel), floor bottom 3.5. The long top edges are 5 along the whole controller, case and cover (user: the same everywhere); only the floor reaches the palm, so `case_outer` keeps its old palm shape below z = 0, and the block is trimmed by the front view (the front_r corners in its hull made the long edges sharper towards the front). The cover cavity is its front view inset by the wall, so the wall stays 2 at the rounded edge.

## Commands

Run from `shield/`.

```
openscad --version          # check it is installed; if missing, tell the user, do not install it
make                        # all STL + PNG into build/
make stl                    # printable parts only
make png                    # previews of everything
make build/test/m3_fit.stl  # one part
make build/vehicle/barrel.png
make pcb                    # regenerate lib/pcb_*.scad after a .kicad_pcb change
make heads                  # regenerate the tiger, rhino and eagle heads from the TRELLIS busts
make docs                   # pictures for the README into docs/images/ (needs ImageMagick)
make clean
```

PNG camera and size are set in `CAMERA` in the Makefile. For another view, run openscad directly, e.g.
`openscad --camera=0,0,0,90,0,90,0 --viewall --autocenter --projection=o --imgsize=1400,700 -o side.png vehicle/assembly_preview.scad`.
Previews in `build/` are scratch output; `build/` is gitignored.

## Workflow

1. Change a `.scad` file.
2. Render its PNG (and STL for printable parts). Check the output for `WARNING` or `assert`.
3. Look at the PNG yourself. For fit questions, render extra views (side, top, section) into the scratchpad.
4. Report what changed, what you checked, and which unverified values the change depends on.

Comment sparingly: only for a non-obvious reason or a constraint. Keep parameters at the top of each file.
