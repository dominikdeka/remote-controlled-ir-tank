# Measurements

Sizes of the off-the-shelf parts used by the bodies. Units mm.
`lib/parts.scad` and `lib/common.scad` copy these values; change both together.
PCB outline, holes and part positions are not here: they come from `kicad/*/*.kicad_pcb` through `make pcb` (see `lib/pcb_*.scad`).

Source tags:
- **measured**: your measurement on the real part or the prototype.
- **brd**: extracted from the KiCad board file (imported from Eagle; the tag keeps its old name).
- **datasheet**: manufacturer datasheet.
- **drawing**: dimension drawing, not from the manufacturer.
- **nominal**: shop page or standard size.
- **guess**: estimate. Measure it before you rely on it.

Status: values tagged drawing, nominal or guess are **unverified** until a test print or caliper check confirms them. Change the tag to `measured` or `verified by print` when they are confirmed.

## Boards and plates

| Value | mm | Source | Status |
|---|---|---|---|
| PCB thickness | 1.6 | measured | ok |
| Base plate thickness (prototype, start value) | 3 | measured | ok |
| Vehicle PCB outline | 98.73 x 99.56 | brd | ok |
| Controller PCB outline | 100 x 55.87 | brd | ok |
| Mounting holes, both boards | 2x 2.8 drill (M3 passes, checked) | brd | ok |
| Standoff under PCB (leads + solder) | 2 | decided; verified by print (`test/pcb_standoff`), both boards | ok |

## Fasteners

| Value | mm | Source | Status |
|---|---|---|---|
| Screw size | M3 | user (label on the screws; a base plate printed for M2.5 was too tight for them) | ok |
| M3 nut across flats / thickness | 5.5 / 2.4 | nominal (ISO 4032) | verified by print (nut traps) |
| Start clearance on hole diameters | +0.2 | decision | tune with the test coupons |
| M3 screw hole / nut trap clearance | +0.3 / +0.4 | `test/m3_fit` print (columns 3 and 4) | ok |

## TT gear motor 48:1 and wheel

Shop: https://botland.com.pl/silniki-dc-katowe-z-przekladnia/3696-kolo-silnik-65x26mm-5v-z-przekladnia-48-1-5903351248129.html
Drawing: `photos/tt_motor_drawing.jpg`, from https://docs.sunfounder.com/projects/sf-components/en/latest/_images/motor_size.jpg

Motor axes: "length" runs from the gearbox end to the motor end (64.4), "width" is across it (22.3), "thickness" runs along the shaft (18.7). Mounted under the plate with the length horizontal and the width vertical.

| Value | mm | Source | Status |
|---|---|---|---|
| Total length (gearbox end to motor end, without tab) | 64.4 | drawing | unverified (the mount does not depend on it) |
| Gearbox width | 22.3 | drawing | verified by print (`test/tt_motor_mount`) |
| Motor clip width | 22.6 | drawing | verified by print (`test/tt_motor_mount`) |
| Thickness along shaft | 18.7 | drawing | verified by print (`test/tt_motor_mount`) |
| Shaft axis from gearbox end | 11.0 | drawing | verified by print (`test/tt_motor_mount`) |
| Shaft axis across width | centred | drawing (by scale) | verified by print (`test/tt_motor_mount`) |
| Shaft protrusion past body | 9.1 | drawing | unverified (the mount does not depend on it) |
| Shaft flats | 3.7 | drawing | unverified (the mount does not depend on it) |
| Shaft boss | 5.5 dia | drawing | verified by print (`test/tt_motor_mount`) |
| Mounting holes | 3x 2.8 dia, through the thickness | drawing | verified by print (`test/tt_motor_mount`) |
| Upper 2 holes: from shaft along length | 20.1 (31.1 - 11.0) | drawing | verified by print (`test/tt_motor_mount`) |
| Upper 2 holes: spacing across width | 17.7 (+-8.85) | drawing, measured by scale | verified by print (`test/tt_motor_mount`) |
| Tab hole: from shaft along length | -13.4 (11.0 + 2.4) | drawing | verified by print (`test/tt_motor_mount`) |
| Tab length past gearbox end | 5.0 | drawing | unverified (the mount does not depend on it) |
| Tab width | 5.7 | drawing, measured by scale | unverified (the mount does not depend on it) |
| Round peg on gearbox side: position from shaft | 11.2 along length | drawing, measured by scale | verified by print (`test/tt_motor_mount`) |
| Round peg diameter | 4.0 | drawing, measured by scale | verified by print (`test/tt_motor_mount`) |
| "7.2" on the side view | unclear (maybe the tab or the 2nd shaft end) | drawing | not needed (mount fits) |
| Wheel diameter | 65 | nominal (shop) | verified by print (`test/caster_mount`, plate level) |
| Wheel width | 26 | nominal (shop) | verified by print (vehicle) |

The shop page notes that the wheels wobble ("figure-eight"). The real ride height may differ from the nominal radius.

## Swivel caster

Shop: https://botland.com.pl/kola-z-oponami/7292-obrotowe-kolko-do-podwozia-robota-5904422301194.html

| Value | mm | Source | Status |
|---|---|---|---|
| Total height | 35 | nominal (shop) | measured |
| Wheel diameter | 25 | nominal (shop) | measured |
| Mounting holes | 4x 5 dia (self-tapping screws 10 long into 2 mm pilot holes, 10 deep) | nominal (shop); screws and pilot size: user | ok |
| Hole spacing | 29 x 24 | user: 1 more than the `test/caster_holes` value (28 x 23) on the printed base plate | verified by print (base plate) |
| Mounting plate size | 40 x 34 | `test/caster_holes` (the 38 x 32 coupon was too small) | ok |
| Mounting plate thickness | 2 | measured | ok |

## Level base plate (derived)

The base plate is level when the caster reaches the same plate underside height as the rear wheels.

```
plate_underside_h = wheel_d / 2 + tt_top_above_axle + motor_top_gap
                  = 32.5 + 11.3 + 2 = 45.8
caster_spacer_h   = plate_underside_h - caster_h = 45.8 - 35 = 10.8
```

- `tt_top_above_axle` = max(22.3, 22.6) / 2 = 11.3: the shaft is centred in the width, so the motor reaches half its width above the axle.
- `motor_top_gap` = 2 (decided): on the prototype an aluminium angle flange sits between the plate and the motor (`photos/vehicle_bottom.jpg`). It also keeps the top motor nut trap clear of the plate.
- Target: level plate and a barrel parallel to the floor, so the spacer is 10.8 (decided). The prototype spacer looks thicker (about 15 mm), which tilts its plate.
- Confirmed by `test/caster_mount` (the plate sits level with the 10.8 spacer). Recompute only if the wheels, motors or caster change.

## IR LED (barrel)

Generic 5 mm IR LED, 940 nm, 60 mW, beam angle unknown.

| Value | mm | Source | Status |
|---|---|---|---|
| Body diameter | 5.0 | nominal | verified by print (barrel) |
| Flange diameter | 5.8 | nominal | verified by print (barrel) |
| Flange thickness | 1.0 | nominal | verified by print (barrel) |
| Height, flange bottom to dome top | 8.6 | nominal | verified by print (barrel) |
| Lead pitch | 2.54 | nominal | ok |
| Seat clearance on body and flange | +0.1 | `test/led_seat` (one notch) | ok |

## IR receivers

TSOP1730, Vishay TSOP17.. datasheet, document 82030 rev. 10 (2001), page 6 "Dimensions in mm".

| Value | mm | Source | Status |
|---|---|---|---|
| Body width | 10.0 +-0.3 | datasheet | ok |
| Body height | 12.5 +-0.4 | datasheet | ok |
| Body depth without lens / with lens | 4.0 / 5.8 +-0.3 | datasheet | ok |
| Lens dome radius | 2.75 | datasheet | ok |
| Centre of sensitive area above body bottom | 9.2 | datasheet | ok |
| Total height incl. legs | 30.6 | datasheet | ok |
| Pins (GND, VS, OUT) | 0, 2.54, 7.62 | datasheet | ok |
| Pins from back face | 1.4 | datasheet | ok |

Mounting: two receivers glued back to back (back faces together), as on the prototype. Pair depth with lenses: 2 x 5.8 = 11.6. With the 3 mm seat (decided: 5 covered the receivers too much; confirmed with `test/tsop_seat`), the lens centre is 6.2 above the block top.

TSOP38238 is an upgrade option only (see `../../docs/hardware-upgrades.md`). It is kept as the `tsop38238` seat parameter.

| Value | mm | Source | Status |
|---|---|---|---|
| Body (w x d x h) | 5.0 x 4.8 x 6.95 | nominal (distributor listing) | unverified |
| Lens centre height, pin offset | 4.5, 1.0 | guess | measure |

## Controller parts

| Value | mm | Source | Status |
|---|---|---|---|
| Joystick cap top above PCB | 36.4 (cap 36-40 above the case floor top) | measured on the printed case | ok |
| Joystick cap diameter, height | 20, 4 | measured | ok |
| Joystick centre from the controller rear edge | 50 (= Eagle y 38.1 with the rear face at y -11.5) | measured on the printed case (checked twice) | ok |
| Joystick centre from the left outer wall | 33 (x 30 with the wall at x -3: 3 left of Eagle x 33.02) | measured on the printed case | ok |
| Joystick lower guard diameter | 25 (under the lid) | measured | ok |
| Joystick lower guard height | not measured; must stay below the lid underside (24.5 above the PCB) | - | verified by print (the cover closes) |
| Joystick module height above PCB (without stick) | 17 | guess | verified by print (the cover closes) |
| Arcade button panel hole | 24 (+0.2 with clip recesses) | `test/button_hole` | ok |
| Arcade button clips (width, reach past the hole edge) | 10, 3 | guess; the recesses fit in `test/button_hole` | ok |
| Panel thickness behind the clips | 2 | `test/button_hole` (1.0 / 1.5 / 2.0 printed) | ok |
| Arcade button bezel diameter | 30 | measured | ok |
| Arcade button height above panel | 10 | guess | not needed (outside the case) |
| Arcade button depth from the panel front face (incl. micro switch) | 33 | measured | ok |
| Arcade button depth with the contacts bent | 23 | user (bends them; 10 less) | verified by print (24 deep block) |
| Arcade button nut outer diameter | 30 | guess | not used (snap-in, no nut) |

## Other parts

| Value | mm | Source | Status |
|---|---|---|---|
| 18650 cell | 18.5 dia x 65.2 | nominal | verified by print |
| Dual 18650 holder (Keystone 1049), footprint | 77.3 x 40.0 | brd | ok |
| Dual 18650 holder, height above PCB | 20 | measured (about) | ok |
| Single 18650 holder, footprint | 77.3 x 20.1 | brd | ok |
| Single 18650 holder, height above PCB | 21.4 (25 above the case floor top) | measured on the printed case | ok |
| NRF24L01+ module | 29 x 15.2 | nominal | verified by print |
| NRF24L01+ height above PCB (on header) | 13 | guess | verified by print |
| NRF24L01+ overhang past vehicle PCB front edge | 19.3 | brd | ok |
| Arduino Nano board | 18.5 x 43.2 | nominal | verified by print |
| Arduino Nano height above PCB (on header) | 11 | guess | verified by print |
| SS12D00G4 body | 8.6 x 3.6 x 3.5 | nominal | verified by print (reachable) |
| SS12D00G4 lever length / travel | 4.0 / 2.0 | nominal (C&K SS12D01G4 listing) | verified by print (reachable) |
| SS12D00G4 pin pitch on the PCB | 2.54 | brd (footprint TL3XPO) | ok |
| 7-segment display BA56-12EWA height | 8 | guess | verified by print |
| Buzzer F/CM12P | 12 dia x 9.5 | guess | verified by print |
| DIL ICs height (with socket) | 7 | guess | verified by print |
| DC-DC step-up module height | 7 | guess | verified by print |
| Gun block height above base plate (prototype) | 40 | measured (about) | ok |
| Barrel axis above base plate (prototype) | 15 | measured (about) | ok |
| Prototype barrel (marker tube) length | 50-60 | measured (about) | ok |

## Prototype reference (photos)

Photos in `photos/`: `prototype.jpg` (both devices), `vehicle_top.jpg`, `vehicle_bottom.jpg`, `vehicle_left.jpg`, `vehicle_right.jpg`, `vehicle_rear.jpg`, `vehicle_motor_mount.jpg`, `controller_front.jpg`, `controller_side.jpg`, `controller_top.jpg`, `controller_top_tape.jpg`.

Values below are estimates from the photos (scaled from the PCB, wheel or joystick). Status for all: photo estimate, measure.

Vehicle:

| Value | Estimate | Source photo |
|---|---|---|
| Base plate length / width | about 165 / 98 | vehicle_top |
| Plate shape | full width under the PCB, then a nose tapering to a flat front | vehicle_top, vehicle_bottom |
| Nose: length / flat front width | about 48 / 33 | vehicle_top |
| Rear axle from the PCB rear edge | about 37 | vehicle_top |
| Overall width over the wheels | about 155 | vehicle_top |
| Motor mount | aluminium angle per motor: flange under the plate, vertical flange inboard of the motor; 2 screws through the holes near the motor end, nuts inboard; tab hole not used | vehicle_bottom, vehicle_motor_mount, vehicle_rear |
| Motor direction | gearbox and shaft at the rear, motor can points forward | vehicle_bottom |
| Gun block (base length x width) | about 40 x 30, on the centre line, in front of the PCB, next to the NRF24 | vehicle_top |
| Gun block front face | leans back, about 15-30 deg from vertical (the "aggressive" look; keep it) | vehicle_left, vehicle_right |
| Caster spacer | wooden block, front face also raked | vehicle_left, vehicle_right |
| LED wires | leave the block through a hole in its side | vehicle_right |
| Receivers | TSOP pair glued back to back on top of the block | vehicle_top, vehicle_left |

Controller:

| Value | Estimate | Source photo |
|---|---|---|
| Button block position | on the PCB +Y edge (opposite the battery holder), confirmed | controller_top |
| Button block (length x depth x height) | about 110 x 34 x 45 | controller_top_tape, controller_front, controller_side |
| Block top above PCB | about 21 | controller_side |
| Block bottom below the base | about 8 | controller_side |
| Base board thickness (wood) | about 13 | controller_side |
| Buttons | centred on the block height, about 60 apart, bezel about 31 | controller_front |

## First controller case print

| Value | Measured | Model | Change |
|---|---|---|---|
| Floor beside the PCB, left and right | 2 | 2.5 (`side_t` 2 + `side_cl` 0.5) | `side_cl` 1, case 106 wide: about 0.5 play for the 2 mm cover walls |
| Block top wall underside above the floor top | 23.5 | 24.2 | Print or measurement about 0.7 low; covered by the 3 mm battery clearance |
| Battery holder top above the floor top | 25 | 23.6 (height guess 20) | Lid underside 28.1 (`block_above_pcb` 26.5) |

## Open checklist

Measure these before the chassis design depends on them:

- [x] Wheel outer diameter (decides ride height): plate level on `test/caster_mount`.
- [x] TT motor: hole positions, round peg position and size. `test/tt_motor_mount` fits a real motor.
- [x] Caster: total height, mounting plate size (40 x 34) and thickness (2).
- [x] Extra Nano VIN capacitors: not in Eagle; the clearance around the Nano is enough on the printed vehicle.
- [x] Heights above the PCB: NRF24L01+, Nano, 7-segment, buzzer, ICs, joystick module and its lower guard. Everything fits under the printed parts.
- [x] Standoff height under the controller PCB: 2, like the vehicle.
- [x] Arcade button: bezel 30 (max 31.6), depth 33 (max 34), panel 3 thick, 2 behind the clips; snap-in, no nut.
- [x] Wire lengths from the PCB to the gun block (TSOPs, IR LED) and to the controller buttons: both devices are wired.
- Joystick module (user): on a pin header, 10 above the PCB top, on two printed 6 mm sleeves 10 long at its button-side holes (the header is on the battery side); M3 x 20 from the module top, nut in the floor like H1/H2, end 2.2 below the nut. The cap is 10 higher than measured (46.4 above the PCB, not checked). The 25 lower guard may now reach into the 29 lid hole.
- [x] Screw lengths (used on the assembled parts): M3 for PCB and motors (motor: 18.7 + wall + nut, about M3 x 25-30). PCB: vehicle M3 x 8 (PCB 1.6 + sleeve 2 + plate 3, nut in the plate, 0.4 below it); controller M3 x 10 (floor sized for it). Gun block: M3 x 8 (foot 3 + plate 3, nut in the plate). Caster: self-tapping screws 10 long (user), about 8 into the spacer behind the 2 mm caster plate; the pilot hole is 10 deep.

## Layout notes from the previews

These come from `vehicle/assembly_preview.scad` and `controller/assembly_preview.scad`. They are inputs for the chassis design, not decisions.

- Vehicle length: the plate is 170 long (max 180, the bed). The barrel sticks out in front of the plate and does not count (decided).
- Nose: the gun block on top and the caster spacer below both end at the plate front edge (decided), so in side view they form a nose. The plate front is 40 wide, as both blocks.
- Vehicle: the NRF24L01+ footprint ends 19.3 mm past the PCB front edge (y 118.8, x 17-32, about 13 mm tall). The gun block wall is 8.1 in front of it. The footprint box is 29.3 long, the module 29 nominal.
- Gun block (`vehicle/gun_block.scad`): 40 high, 40 wide (as the caster spacer), 20 long flat top for the TSOP pair, front face raked 30 deg, so 43.1 long at the base (y 126.9-170). Printed on the wall rear face, so the barrel bore is round and square to the wall.
- Wall: the rear 4 mm of the gun block, full plate width (100), sides sloping from the block top down to 15 at the plate edges.
- Barrel: separate part, slid into the block (bore clearance +0.2, from `test/barrel_fit`); its rear end (LED, cap) is flush with the wall rear face (y 126.9), so the LED is reachable from behind. Chosen barrel: the 50 mm one from `test/barrel_funnel` (LED 5 deeper, bore opening into a funnel to the muzzle), ends at y 176.9, 15.6 past the block face at axis height (decided).
- TSOP legs: the pair sits 3 deep (bottom z 37, confirmed with `test/tsop_seat` and the real receivers) on two 2 mm ledges. Below is a cavity for the leg joints down to z 23.7 (1.6 above the barrel bore), so legs can be at most 13.3 long (decided: shorten them). The wires run in a 6 x 5 channel to the wall rear face, above the barrel. The rear part of the seat (pocket rear wall, rear ledge, channel roof; 10.2 wide, 6.1 deep, z 28.7-40) is a separate gate held by a 3 x 3 tab on each side in a slot, like the decorations. Pull it up and the pair lifts out with the wires soldered (confirmed on the print). Tab gap 0.2 thick, 0.2 wide each side (the `test/deco_hook` values): confirmed on the printed gun block and gate (2026-11-29).
- Gun block mounting: 3 mm foot in front of the wall, 2x M3 (x +-25, 8 in front of the wall rear face), nuts in traps in the base plate bottom. Two L hooks at the wall (x +-37) and a T hook under the block (22 in front of the wall rear face) go through plate slots and lock when the block slides back 4. The T hook fit is confirmed on the printed gun block (2026-11-29). The foot tapers like the plate nose; the nose is 39 long (prototype about 48) so it starts just behind the wall front face.
- Base plate (`vehicle/base_plate.scad`): one piece with both motor walls (as `test/tt_motor_mount`, 27.3 below the plate) and the caster spacer (10.8, raked front). Printed top face down. Rear axle at y 18.4 (decided): the motor walls end at the plate rear edge, the wheels stick out 14.1 behind it. The PCB H2 nut trap is above the left motor (2 mm gap), so put that nut in before the motor. Motor wire slots 5 x 10 at y 99-109, in line with each motor, starting at the PCB front edge (moved 5 closer to the motors, decided), about 27 from the motor front end. About 70 cm3 solid.
- PCB: 2 mm sleeves at the two holes (H1, H2) and 2 mm rests at the two other corners. The rest under the battery holder (corner 90.2, 10.2) hit a holder solder lug on the prototype, so it moved 8 mm towards the holder centre, to (82.5, 12.4), 2.9 clear of the lug pad. The rests have a 3 mm peg in a blind hole in the plate.
- Caster (y 146.8) sits under the gun block. It is held by 4 self-tapping screws from below in 2 mm pilot holes, 10 deep (decided). A 0.15 ring slit 1.6 out from each hole makes the slicer print walls around it instead of infill. The spacer front face is raked 30 deg (leans back going down, as on the prototype); its top reaches the plate front edge (y 170). It is as long as the gun block (from y 126.9), and the caster plate sits at its front end.
- Vehicle: with `motor_top_gap` = 2, the top motor nut trap clears the plate (flat about 1.9 below it). With 0 it touched the plate.
- Controller case (`controller/case.scad`): one piece, printed on the block front face, so the button holes are round and the standoffs are part of the floor. Button block 24 deep (decided: the user bends the button contacts, buttons then 23 deep), 37.1 high (z -7 to 30.1), buttons at x 20 and 80, z 11.55. The block is open at the rear and the floor stops at the PCB edge, except a 26 mm strip between the buttons. The floor is solid, 7 thick (z -7 to 0): an M3 x 10 PCB screw ends 0.6 above the case bottom. Nuts go in through closed hex tunnels from the bottom (nut top 1 below the floor top), so they cannot fall into the floor. Edges rounded 5, the front face 2.5 (the 30 bezel needs 30.7 flat face), the floor bottom 3.5 (half the floor). The floor runs on under the palm rest.
- Controller cover (`controller/cover.scad`): palm rest (rear wall 10 thick, 1.5 behind the PCB rear edge: the power switch body sits on the edge, photo about 1 past it), lid 2 thick flush with the block top (z 28.1-30.1, 3.1 above the measured battery holder top, `battery_cl` 3), side walls 2 thick 1.0 outside the PCB, so the case is 106 wide. Hinge axis on the rear face at the floor top (y -11.5, z 0): case rings (r 4, 6 wide, at x 15 / 50 / 85, pin hole 4.4 teardrop), cover hubs (3 wide) with a 4 mm pin stub through each ring, radial clearance 0.4; slide-in 7. The stubs are 6.9 long cantilevers when printed; `test/hinge` checks sag and picks the ring width (4 / 5 / 6). The floor and the cover are cut back to r 4.4 around the axis, so the hinge shows as a channel along the rear bottom. Opens to about 105 on a table. Side walls run on 2 below the floor top (full 2 thickness) into 2.3 wide, 2 deep steps along the floor side edges, open to the outside (user: one thick step; the 1.05 lips in 1.35 steps slid off outwards when pressed). Finger notch: half round, 10 wide, in the right wall bottom edge, centre 8 behind the cover front end (user). The hand keeps the cover shut. Front corners: triangles from the lid to the side walls, legs 7 from the inner faces, 2 thick (user), clear of the Nano and the NRF24 (both end before y 53). No front wall: the lid front edge is free over the button wires. Lid hole: joystick only, 31 wide (user: the tilted stick must not touch it; 25 and 28 were too tight, 29 got 2 more as a margin), open to the lid front edge (U shape, user), centre 1 left of the Eagle joystick position, y as Eagle (measured: 33 from the left outer wall, 50 from the rear face, but the stick leant 1 left, so 2 left and 1 back as a margin; then moved 1 right and 1 forward, user; the first print gave 1 left and 3 forward); no LED hole. The cap (20, z 36-40) stays above the lid top (30.1). A round hole would leave a lid strip in front that sweeps through the cap front edge when opening (with 28: cap pushed back about 2.7 at its top edge; closing would press it down and forward); the U slot removes that strip. Switch, reset, USB, battery and battery LED: open the cover. First print: the cover stopped 5 high at the front. Its bottom lay flat on the floor up to the hinge cut (r 4.4), while the cover hangs on the pins 0.2 low in the holes (stubs may also sag), so a few tenths at the axis tilted it about 4 deg. Now the cover bottom (and the lips) rise from 0 at the cover front end to 0.8 (`close_gap`) at the axis: it rests on the side wall front ends. The first cover also had slits at the rear of the top side edges: the radius grew to 8 towards the palm, and the square cavity corner (2 in) came out through it. Third iteration (user): case and cover both reprinted; long top edges 5 along the whole controller (was 5.73 on the cover and 5 to 5.73 on the block). Open, the cover often slid off the pins (user). Hinge caps (`controller/hinge_cap.scad`, user idea): discs 7.6 x 3 glued on the stub tips (0.5 out past the left face of each ring), centred by a 4.4 pocket 0.4 deep; 0.5 sideways play left, 0.2 radial room in the r 4.4 channel with the cover 0.2 low. Printed (user).
- Controller PCB support: 2 mm standoffs at H1, H2 and at the two joystick module holes on the button side (22.86, 52.07) and (43.18, 52.07) (Eagle package holes; no pad or via within 8), and 2 mm rests at (7, 3), (69, 53) and under the joystick (33, 38.1). The first rests at (4.5, 4.5) and (89, 53.2) were only 1.0-1.2 from a battery holder lug and a resistor lead, so they moved. All rests are now at least 3.3 clear of the bottom pads, holes and vias (checked against the .brd).
