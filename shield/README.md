# shield

3D-printable bodies for the IR tank and its controller, replacing the wooden prototypes (`docs/photos/prototype.jpg`). They fit the current PCBs and parts without changes.

Status: all parts are printed and tested (vehicle, controller, decorations, mascots).

![Vehicle with the rhino heads](docs/images/vehicle.png)
![Controller](docs/images/controller.png)

Decoration heads for the gun block wall (bull, shark, tiger, rhino, eagle) and the matching mascots engraved on the controller:

![Decoration heads](docs/images/heads.png)
![Controller mascots](docs/images/mascots.png)

The pictures are renders made by `make docs`.

## Contents

| Path | What |
|---|---|
| `lib/` | Shared parameters, part sizes, generated PCB data |
| `tools/kicad2scad.py` | Extracts PCB outline, holes and part positions from `../kicad/*/*.kicad_pcb` |
| `tools/cut_head.scad` | Writes a cut, turned and scaled head of an animal model as STL (rhino, tiger, eagle); shared code in `lib/deco_head.scad` |
| `vehicle/barrel.scad` | IR gun barrel with LED seat, rear cap and a funnel to the muzzle (the 50 mm `test/barrel_funnel` version) |
| `lib/vehicle_layout.scad` | Vehicle layout: plate size, axle, caster and gun block positions |
| `vehicle/base_plate.scad` | Base plate with the motor walls and the caster spacer |
| `vehicle/pcb_standoff.scad` | PCB standoff sleeves and corner rests |
| `vehicle/pcb_rest.scad` | One corner rest (no hole), as a spare |
| `vehicle/gun_block.scad` | Gun block with the wall, barrel bore, TSOP seat and wire channel |
| `vehicle/tsop_gate.scad` | Removable rear part of the TSOP seat; pull it up to take the receivers out with their wires |
| `controller/case.scad` | Controller case: floor with standoffs and the button block, one piece |
| `controller/cover.scad` | Controller cover: palm rest, lid and side walls, one piece, hinged at the floor rear edge; round joystick hole |
| `controller/joystick_sleeve.scad` | Two 10 mm sleeves between the controller PCB and the joystick module |
| `controller/hinge_cap.scad` | Three caps glued on the cover pin stub tips, so the open cover cannot slide off the hinge |
| `vehicle/deco_*.scad` | Decoration heads that hang on the gun block wall, two per STL (one for each side). Bull and shark are drawn in code; tiger, rhino and eagle are cut from TRELLIS meshes of the user's AI pictures (`make heads`) |
| `lib/controller_mascots.scad` | Mascot line drawings engraved on the controller block top, one per pair (`pair_mascot`) |
| `lib/controller_layout.scad` | Controller sizes and the outer shape shared by the case and the cover |
| `vehicle/assembly_preview.scad`, `controller/assembly_preview.scad` | PCB + parts + layout placeholders, for checking, not printable |
| `test/` | Fit-test coupons |
| `docs/measurements.md` | Part sizes with source and status, open checklist |
| `docs/images/` | README pictures, made by `make docs` |

## Render

Needs OpenSCAD (tested with 2021.01), Python 3 for `make pcb` and ImageMagick for `make docs`.

```
cd shield
make            # STL + PNG into build/
make stl
make png        # also build/vehicle/assembly_preview_{side,front,top}.png
make pcb        # after changing a .kicad_pcb file
make heads      # tiger, rhino and eagle decoration heads from vehicle/deco_*_trellis.stl
make docs       # README pictures into docs/images/
make clean
```

## Print

Bambu Lab A1 mini, 0.4 mm nozzle, Bambu PETG HF Black (all parts), 0.2 mm layers, no supports. Each STL is already in print orientation.

Print the coupons first, in this order, and tune `clearance` in `lib/common.scad`:

| Coupon | Checks |
|---|---|
| `test/m3_fit` | M3 hole and nut trap clearance (0.1 to 0.4, label = tenths); done: `m3_cl` 0.3, `m3_nut_cl` 0.4 |
| `test/pcb_standoff` | Standoff height under the PCB, nut trap from below |
| `test/led_seat` | LED seat clearance 0.1 / 0.2 / 0.3 (notches = tenths), rear cap; done: `led_seat_cl` 0.1 |
| `test/tsop_seat` | Seat for two TSOP1730 glued back to back, legs straight down (set `tsop = tsop38238` for the upgrade) |
| `test/tt_motor_mount` | TT motor holes, shaft and peg positions from the drawing |
| `test/caster_mount` | The computed spacer height (printed on top) |
| `test/caster_holes` | Caster hole pattern (now 29 x 24, user: the printed plate was 1 mm short) on a 3 mm plate the size of the caster plate: lay the caster on it, pass M3 screws through both (done: holes match, plate is 40 x 34) |
| `test/hinge` | Controller cover hinge: floor piece with three rings and a palm rest piece with three hubs and pin stubs, pin length in the ring 4 / 5 / 6 (notches 1 / 2 / 3). Stubs print round, slide in from the side, turn about 105 deg without binding |
| `test/button_hole` | 24.2 mm button hole with clip recesses, panel behind the clips 1.0 / 1.5 / 2.0 thick (label); done: `btn_clip_panel_t` 2. Turn the button so its clips sit in the recesses |
| `test/barrel_funnel` | Wide-beam barrels in three lengths: bore opening into a funnel to the muzzle, LED deeper; done: the 50 mm one is `vehicle/barrel` |
| `test/barrel_fit` | Barrel fit in the gun block bore, clearance 0.1 / 0.2 / 0.3 (notches = tenths); done: `barrel_fit_cl` 0.2 |
| `test/mascot_mark` | The pair mascot engraved on an upright plate, as on the controller block top (`name` at the top). Check the thinnest gaps (eye whites, about 0.5) |
| `test/deco_hook` | Decoration mount: a wall piece with one pocket and three dummy heads, tab gap 0.2 / 0.1, 0.2 / 0.2, 0.4 / 0.2 (notches); done: 0.2 / 0.2 |
| `test/flange_hook` | Gun block hooks: a plate strip with three slots and three flange pieces, hook play 0.1 / 0.2 / 0.3 (notches = tenths); done: `hook_vcl` 0.2 |
| `test/tsop_gate` | TSOP seat section of the gun block and three gates, tab gap 0.1 / 0.2 / 0.3 (notches = tenths). Gate in: flush, no play; gate out: the receiver pair and wires lift out |

Barrels print muzzle down. Use a brim for all three.

Vehicle parts, all in print orientation, no supports:

| Part | Notes |
|---|---|
| `vehicle/base_plate` | Top face on the bed (the motor walls and the caster spacer grow up). Print `test/tt_motor_mount`, `test/m3_fit` and `test/caster_mount` first |
| `vehicle/pcb_standoff` | 3 sleeves and 3 rests (2 mm, one spare each); rests peg up |
| `vehicle/pcb_rest` | One rest from the set above, peg up |
| `controller/joystick_sleeve` | Standing. The joystick module sits on a pin header 10 mm above the PCB; M3 x 20 from the module top through the sleeve and the PCB, nut in the case floor |
| `controller/hinge_cap` | Six 7.6 x 3 discs (`cap_count`, three per controller), pocket up. Glue one on each pin stub tip, left of each ring (see Controller cover) |
| `vehicle/gun_block` | On the wall rear face, no brim. `barrel_fit_cl` is set from `test/barrel_fit`. Fitting: put the two wall hooks and the front T hook through their plate slots with the block 4 mm forward, slide it back, screw it down |
| `vehicle/barrel` | Muzzle down, with a brim |
| `vehicle/tsop_gate` | Upright, no brim |
| `vehicle/deco_*` | Two heads per STL, back face (the neck cut) down, no supports. The model heads (tiger, rhino, eagle) have small overhangs at the ears, the fur and the horn or beak tip; they print fine. Drop the tab into the wall pocket from above |

Controller case (`controller/case`): on the button block front face, no supports. Standoffs and rests are part of the case. Button holes are 24.2 with clip recesses, 2 mm behind the clips (from `test/button_hole`). Inside the block the floor edge bridges about 35 mm on each side of the middle strip. The front face edges end in a small 45 deg flat on the bed. Bend the button contacts before fitting: the block is 24 deep. The block top has an engraved mascot, head to the front (`pair_mascot` in `lib/controller_layout.scad`: `bull`, `eagle`, `shark`, `tiger` or `rhino`; one case without editing: `openscad -D 'pair_mascot="shark"' -o case_shark.stl controller/case.scad`). The floor side edges have 2.3 wide, 2 deep steps for the cover side walls.

Controller cover (`controller/cover`): top face down, no supports; the hinge pin stubs print sideways at the top (4 mm, one-sided overhang). Print `test/hinge` first. Fitting: hold the cover open, about 7 mm to the right of its place, lower the hubs into the groove at the floor rear edge, slide it left so the pins go into the rings, close it. The joystick slot is open to the lid front edge, so the cap can stay on. Closed, the side walls reach 2 mm down into the floor steps; open it with a finger in the notch at the bottom of the right wall, near the front; a gap of up to 0.8 mm under the palm rest is on purpose: the cover rests on the front ends of its side walls, not at the hinge. Small triangles join the lid and the side walls at the front end. The side walls carry the pair number (`pair_no` in `lib/controller_layout.scad`; set the same `veh_no` in both sketches). Open, the side walls leave their steps and the cover can slide right off the pins. To stop that, glue a cap (`controller/hinge_cap`) on each pin stub tip, which sticks out 0.5 on the left of each ring: cover on, pushed left, a little gel glue in the cap pocket only (none on the stub, so it cannot run into the ring), cap pushed on from the rear. The cover then keeps 0.5 sideways play and comes off only by breaking the glue.

## Components

Upgrade options are listed in [`../docs/hardware-upgrades.md`](../docs/hardware-upgrades.md). Sizes are in [`docs/measurements.md`](docs/measurements.md).

### Vehicle

| Part | Value / model | Source | Notes |
|---|---|---|---|
| Arduino Nano | Nano | KiCad `U$1` (NANO) | Two extra caps on VIN, keep clearance |
| Radio | NRF24L01+ module | KiCad `NRF24L0` | Hangs 19.3 mm past the PCB front edge |
| Motor driver | L293D | KiCad `IC3` (DIL16) | |
| Shift register | 74HC595N | KiCad `IC2` (DIL16) | Drives the display |
| AND gate | 74ALS08N | KiCad `IC1` (DIL14) | Combines the two receiver outputs |
| Display | 3-digit 7-segment BA56-12EWA | KiCad `UNK7SEG0` | Hit counter |
| Buzzer | F/CM12P | KiCad `SG1` | |
| Battery holder | Keystone 1049, dual 18650 | KiCad `B1` | About 20 mm tall, tallest part on the PCB |
| Low battery LED | 5 mm LED | KiCad `BATTERY0` | |
| Capacitor | 22 uF | KiCad `C1` | |
| Resistors | 180 (x3), 30K (x2), 160 (x2), 100 | KiCad `R1`-`R8` | |
| Pin header | 4-pin | KiCad `SV1` (MA04-1) | |
| Power switch | SS12D00G4 | KiCad `S1` (footprint TL3XPO) | Must stay reachable |
| IR LED connection | - | KiCad `IR0` (LED5MM footprint) | Wire point only, LED sits in the barrel |
| IR receiver connections | - | KiCad `TSOP1`, `TSOP2` | Wire points only, receivers sit on the gun block |
| Mounting holes | 2x 2.8 | KiCad `H1`, `H2` | M3 (checked: it passes) |
| Cells | 2x 18650 | measure | No BMS |
| Drive motors + wheels | 2x TT motor 5 V 48:1, wheel 65 x 26 | [Botland 3696](https://botland.com.pl/silniki-dc-katowe-z-przekladnia/3696-kolo-silnik-65x26mm-5v-z-przekladnia-48-1-5903351248129.html) | Mount through the side of the body |
| Caster | Swivel caster, 25 mm wheel, 35 mm tall | [Botland 7292](https://botland.com.pl/kola-z-oponami/7292-obrotowe-kolko-do-podwozia-robota-5904422301194.html) | 4x 5 mm holes, 29 x 24 |
| IR LED (gun) | Generic 5 mm, 940 nm, 60 mW | measure | In the barrel |
| IR receivers | 2x TSOP1730 | Vishay datasheet 82030 | Glued back to back on top of the gun block, one forward, one backward |
| Extra VIN capacitors | Ceramic + electrolytic | measure | Soldered to the Nano VIN, not in Eagle |
| Screws | M3 + nuts (PCB, motors, gun block), self-tapping screws 10 long (caster) | measure | Lengths in the measurements checklist |

### Controller

| Part | Value / model | Source | Notes |
|---|---|---|---|
| Arduino Nano | Nano | KiCad `U$2` (NANO) | |
| Radio | NRF24L01+ module | KiCad `NRF24L0` | |
| Joystick | 2-axis + button | KiCad `U$1` (JOYSTICK-2AXIS-BUTTON) | Cap 20 mm wide, top 36.4 mm above the PCB |
| Step-up converter | DC-DC 5 V module | KiCad `U$3` | |
| Battery holder | Single 18650 | KiCad `B1` | |
| Low battery LED | 5 mm LED | KiCad `BATTERY0` | |
| Capacitor | 22 uF | KiCad `C1` | |
| Resistors | 10k (x2), 160 | KiCad `R1`, `R2`, `R6` | |
| Pin header | 4-pin | KiCad `SV1` (MA04-1) | |
| Power switch | SS12D00G4 | KiCad `S1` (footprint TL3XPO) | At the PCB edge, must stay reachable |
| Mounting holes | 2x 2.8 | KiCad `H1`, `H2` | M3 (checked: it passes) |
| Cell | 1x 18650 | measure | No BMS |
| Buttons A and B | 2x 24 mm arcade button with micro switch | measure | Front face, wired to the PCB |
| Screws | M3 x 10 + nuts (PCB) | measure | The floor is sized so a 10 mm screw ends inside it |
