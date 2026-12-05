---
name: new-pair
description: Guide the user through a new animal for a tank/controller pair in this repo - the 3D head decoration for the vehicle wall ("maskotka", from a Gemini clay picture through TRELLIS on Hugging Face and `make heads`) and the line drawing engraved on the controller block top ("medalion", `pair_mascot`, drawn in code after a Gemini black-and-white emblem). Use it whenever the user wants a new or replacement animal head, mascot, medallion or pair (rhino, lion, wolf, dragon, ...), mentions Gemini pictures, TRELLIS, Hugging Face, a GLB, `make heads` or `deco_*_trellis.stl`, or says "nowa para", "maskotka", "medalion", "zrób nosorożca/lwa/...", even when only one of the two parts is asked for.
---

# New pair: head decoration and medallion

A pair is one vehicle and its controller. Each pair has an animal:

| User's word | What it is in the repo |
|---|---|
| maskotka (3D head) | Decoration on the gun block wall: `shield/vehicle/deco_<animal>.scad`, head STL from `make heads` |
| medalion | Line drawing engraved on the controller block top: `pair_mascot` in `shield/lib/controller_layout.scad`, drawn in `shield/lib/controller_mascots.scad` |

The two parts are independent: do the one the user asks for, offer the other. Read `shield/CLAUDE.md` first; its rules hold (sizes, print, docs, no commits without the user).

Every step needs a picture or a decision from the user. Say what you need in one short message and wait; do not guess a picture or a pair number.

## Step 0: animal and pair number

- Pairs used so far: the comment above `pair_no` in `shield/lib/controller_layout.scad`. Radio slots are `pipes[]` and `channels[]` in both sketches, 0-4. A sixth pair needs new table entries in both sketches: ask first.
- A head may already exist (`ls shield/vehicle/deco_*.scad`). Replacing one: copy its build render and STL to the scratchpad first, for the old/new comparison.
- `veh_no` in the sketches is set when flashing, not committed (the user reverted such a change).

## Part A: 3D head (maskotka)

### A1. Gemini clay picture

Fill `assets/clay-bust-prompt.txt`: `{ANIMAL}`, `{MOUTH}` ("mouth closed", or "mouth open with few thick fangs") and `{FEATURES}`, the 4-6 forms that make this animal readable at 2 cm (rhino: big thick horn curving up with a blunt tip, small second horn, thick upright ears, deep wide skin folds). Write it to a scratchpad file and open it with `code -r` (the user copies it into Gemini). Tell the user to attach `shield/lib/tiger_clay.jpg` as the style reference: the heads then match.

Why these words: TRELLIS smooths fine detail. The tiger's carved stripes came out under 0.15 mm deep at 2 cm (they do not print), and its thin fangs 0.2-0.4 mm. A horn or ear curving back becomes a sideways overhang, because the head prints face up.

Check the picture: three-quarter view, white background, bust with a neck, no base, nothing thin. Copy it to `shield/lib/<animal>_clay.jpg` (the user's AI pictures are free to publish).

### A2. TRELLIS on Hugging Face

Space: `https://huggingface.co/spaces/trellis-community/TRELLIS` (TRELLIS v1, MIT). TRELLIS.2 needs PRO.

1. Load the agent-browser skill. `agent-browser session list`: a session `hf` is usually still logged in to the user's free account. Use the huggingface.co URL; the `*.hf.space` URL does not use the account's quota. Reload the page so it is empty.
2. The upload field is in a cross-origin iframe that `agent-browser upload` cannot reach. Ask the user to click **Upload file**, pick the picture and click **Generate & Extract GLB** once. The free quota is small, and quick repeated requests got a 30 min block.
3. When the user sees the 3D preview: `agent-browser --session hf network requests | grep sample.glb`, take the newest URL. Download it with curl into a new empty scratchpad folder.
4. `python3 -I scripts/meshtool.py glb2stl sample.glb shield/vehicle/deco_<animal>_trellis.stl`. It drops stray triangles (the rhino GLB had one) and must report "closed". If not, repair as in the memory note `openscad-mesh-limits` (split non-manifold vertices, fan-fill the holes).
5. Render the raw mesh from 4 sides and look at it. If it is soft or blobby, say so and suggest a better picture; do not polish a bad mesh.

### A3. Cut, turn, scale

The user allows only cut, turn and scale: no reshaping, widening, flattening or pitching. If a part is too thin to print, report it; do not reshape it without asking.

- `meshtool.py symfit` gives yaw, roll and the mirror plane. TRELLIS heads so far were already symmetric (0, 0), so `src_turn=[90,0,0]` alone faced them +Y.
- `meshtool.py profile` lists, per y slice of the bust, the z range and half width (cut frame: head towards -y).
- Choose in source units:
  - `head_scale`: about 20 wide and about 21-22 high. Wide heads are limited by width (tiger 29.5), tall ones by height (rhino 40, 17.7 wide).
  - `back_y`: far enough behind the ears that the model's own nape hides the mount, but at most 25 long ((back_y + 0.5) * scale). Too close to the head, the mount core shows as a flat-sided box.
  - `low_z = top_z - 21 / head_scale` puts the top at 17.5 with `bottom_z = -3.5`. `centre_x` comes from symfit.
- Add one line to the `heads` rule in `shield/Makefile` (copy the tiger or rhino line). Run `make heads`; the other heads must not change (`git diff --stat`).
- `shield/vehicle/deco_<animal>.scad`: copy `deco_rhino.scad` (its last line places two copies, one per wall side) and rewrite the header (source, picture, cut, overhangs).
- `make build/vehicle/deco_<animal>.stl`: no WARNING, no assert.

### A4. Checks and renders

- `scripts/render_views.sh deco_<animal> <scratchpad>`: front, side, 3/4, top at a fixed scale, print orientation, and the fit on the gun block hooks. Open the PNGs with `code -r`. Judge them critically: at 2 cm the head must read as the animal from the front and the side.
- `meshtool.py overhang shield/build/vehicle/deco_<animal>.stl`: the build STL holds two copies, so halve the total; report the area per head besides the mount bridge (about 106) and where it is. For comparison per head, rhino 38, eagle 18, tiger 96 (cheek fur; it printed fine).
- `meshtool.py sections shield/vehicle/deco_<animal>_head.stl z 14,15,16,17` (ears) and other planes through horns, fangs and tips: mean width under 0.8 prints badly with a 0.4 nozzle, under 0.4 not at all.
- For a replacement, add an old/new sheet: same cameras, old in another colour.

### A5. Docs

Update `shield/CLAUDE.md` (Layout: the `*_trellis.stl` and `*_head.stl` line; Design intent: one paragraph per head with size, cut, thin parts, overhang, "Not printed yet"), the `heads` comment in the Makefile, `shield/README.md` if a part is new, and the memory note `deco-from-model`. A new animal also goes into `docs/gallery.scad`, `deco_head_of()` in `vehicle/assembly_preview.scad` and `ANIMALS` in the Makefile; then `make docs` refreshes the README pictures. Offer the STL for printing. The user prints it and reports back; then record "printed" in CLAUDE.md.

## Part B: medallion (controller block top)

### B1. Gemini emblem

Fill `assets/emblem-prompt.txt`: `{VIEW}` is "in side profile, facing right" (snout to +X, like the eagle and shark) or "seen from the front, symmetric" (like the bull and tiger); `{FEATURES}` are the forms to show. Write it to a file and open it with `code -r`. The emblem is only a template, not traced, so its line widths do not matter. Keep it in the scratchpad unless the user wants it in the repo.

### B2. Draw it in code

All mascots are drawn the same way (user): outlines and `[x, y, r]` chains with `mascot_chain`, lines `mark_line_w` (0.8), tapered stripe tips, white gaps (eye whites) at least 0.5. Copy the closest existing animal in `shield/lib/controller_mascots.scad` (profile: eagle, shark; front view: bull, tiger; front views draw the right half and mirror it). The size should be close to the others (about 20-25 wide, 19-21 high; the block top flat is 22.5 deep).

Work in a scratchpad folder with `scripts/emblem.py` (`python3 -I`):

1. `emblem.py frame <emblem> 20.4 <dir>`: scales the emblem's black box to 20.4 mm high and writes a 1 mm grid over it plus four quarter crops; `emblem.py zoom <dir> x0 y0 x1 y1` gives a 0.5 mm grid on busy spots (eye, ear, nose). Read the points from them. Automatic centre lines (skeleton) of the emblem came out fragmented: reading by hand plus the overlay was faster.
2. Draft the data and `<animal>_drawing()` in a scratchpad `.scad` that `use`s `lib/controller_mascots.scad` (for `mascot_chain`, `mascot_outline`) and includes `lib/common.scad` (its `$fs = 0.3` makes the circles as in the case; the default `$fs` gives coarse circles and different gaps). Typical parts: the head outline as a point list for `mascot_outline()`, filled polygons for black areas (inner ear, far ear, nostril, the corner where folds meet), chains for the strokes, a circle for the pupil.
3. `emblem.py overlay <dir> draft.scad out.png`: the drawing in red over the emblem. Correct until it follows the picture. Following the picture closely is what satisfied the user; free "inspired by" drawings did not.
4. Gap and line test, as 2D SVGs measured by `emblem.py blobs`:
   ```
   difference() { offset(r = -0.25) offset(r = 0.25) drawing(); drawing(); }   // gaps under 0.5
   difference() { drawing(); offset(r = 0.25) offset(r = -0.25) drawing(); }   // lines under 0.5
   ```
   Small notches where two lines meet at an acute angle are fine, and so are tapered tips (r 0.25). Fix everything else. The emblem's lines are about half as thick as ours, so its gaps close up: move a line a little, shorten a tip, drop the smaller of two parallel curls, or make a narrowing inside solid (the rhino's horn tips). Say what you changed against the picture.
5. Move the data into `lib/controller_mascots.scad` (copy the closest animal: comment, data, `<animal>_x`, `<animal>_y`, `<animal>_drawing()`), add it to `mascot_size()`, `mascot_mark()`, the header comment and the names in `controller_layout.scad`. Repeat step 4 on `mascot_mark("<animal>")`, and render it next to the other mascots at the same scale: same line weight, similar size (eagle 24.7 x 20.4, rhino 24.2 x 20.3).
6. `test/mascot_mark.scad` with `-D 'name="<animal>"'` is the coupon to print before any case.

### B3. Pair settings

Set `pair_no` and `pair_mascot` in `controller_layout.scad` only for the controller the user is about to print. Record the new pair in the pairs comment and in CLAUDE.md (the controller paragraph lists each mascot with its size). Run `make docs` so the mascot strip in the README shows it.

## Report

Short, in the user's chat language: what changed, what you checked (with numbers), the values it depends on that are not printed yet, the files to print. Do not commit; when the user asks, commit only this pair's files and lines (other sessions may have work in the same files).
