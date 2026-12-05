OPENSCAD ?= openscad
PYTHON ?= python3
BUILD := build

SOURCES := $(wildcard vehicle/*.scad controller/*.scad test/*.scad)
PREVIEWS := $(filter %/assembly_preview.scad,$(SOURCES))
PRINTABLE := $(filter-out $(PREVIEWS),$(SOURCES))

STL := $(PRINTABLE:%.scad=$(BUILD)/%.stl)
PNG := $(SOURCES:%.scad=$(BUILD)/%.png)

VIEW_OPTS := --viewall --autocenter --imgsize=1200,900 --colorscheme=Tomorrow
CAMERA := --camera=0,0,0,55,0,25,0 $(VIEW_OPTS)

# Extra vehicle preview angles: build/vehicle/assembly_preview_<view>.png.
VIEW_side := 0,0,0,90,0,90,0
VIEW_front := 0,0,0,65,0,145,0
VIEW_top := 0,0,0,0,0,0,0
VEHICLE_VIEWS := $(foreach v,side front top,$(BUILD)/vehicle/assembly_preview_$(v).png)
# Gun block from the flange side (floor hooks) and straight from the front (decoration hooks).
GUN_BLOCK_VIEWS := $(BUILD)/vehicle/gun_block_hooks.png $(BUILD)/vehicle/gun_block_front.png $(BUILD)/vehicle/gun_block_rear.png

.PHONY: all stl png pcb heads docs clean

all: stl png

stl: $(STL)

png: $(PNG) $(VEHICLE_VIEWS) $(GUN_BLOCK_VIEWS)

$(BUILD)/%.stl: %.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -d $@.d -o $@ $<

# Assembly previews use preview mode, so colors and % ghosts stay visible.
$(BUILD)/%.png: %.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -d $@.d $(if $(filter $<,$(PREVIEWS)),,--render) $(CAMERA) -o $@ $<

$(BUILD)/vehicle/assembly_preview_%.png: vehicle/assembly_preview.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -d $@.d --camera=$(VIEW_$*) $(VIEW_OPTS) -o $@ $<

$(BUILD)/vehicle/gun_block_hooks.png: vehicle/gun_block.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -d $@.d --render --camera=0,0,0,60,0,200,0 $(VIEW_OPTS) -o $@ $<

# Printed on the wall rear face, so looking down on the print is looking at the front (tilted to show the hooks).
$(BUILD)/vehicle/gun_block_front.png: vehicle/gun_block.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -d $@.d --render --camera=0,0,0,35,0,180,0 $(VIEW_OPTS) -o $@ $<

# From below the print is the wall rear face: TSOP gate recess, wire channel, barrel bore.
$(BUILD)/vehicle/gun_block_rear.png: vehicle/gun_block.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -d $@.d --render --camera=0,0,0,215,0,0,0 $(VIEW_OPTS) -o $@ $<

pcb:
	$(PYTHON) tools/kicad2scad.py ../kicad/ir_remote_controlled_veh/ir_remote_controlled_veh.kicad_pcb pcb_vehicle lib/pcb_vehicle.scad
	$(PYTHON) tools/kicad2scad.py ../kicad/remote_controller/remote_controller.kicad_pcb pcb_controller lib/pcb_controller.scad

# Decoration heads cut from TRELLIS busts (glTF frame: +Y up, face +Z), top 17.5. Tiger 20.2 wide,
# 23.6 long; rhino 17.7 wide, 24.8 long (its height limits the scale); eagle 20.4 wide, 24.9 long,
# cut flat under the feather ruff (cut_z). Not part of `all`: the head STLs are in the repo.
heads:
	$(OPENSCAD) -D 'src="../vehicle/deco_tiger_trellis.stl"' -D 'src_turn=[90,0,0]' -D back_y=0.3 -D centre_x=0 \
		-D low_z=-0.308 -D head_scale=29.5 -D bottom_z=-3.5 -o vehicle/deco_tiger_head.stl tools/cut_head.scad
	$(OPENSCAD) -D 'src="../vehicle/deco_rhino_trellis.stl"' -D 'src_turn=[90,0,0]' -D back_y=0.12 -D centre_x=0 \
		-D low_z=-0.145 -D head_scale=40 -D bottom_z=-3.5 -o vehicle/deco_rhino_head.stl tools/cut_head.scad
	$(OPENSCAD) -D 'src="../vehicle/deco_eagle_trellis.stl"' -D 'src_turn=[90,0,0]' -D back_y=0.22 -D centre_x=0 \
		-D low_z=-0.147 -D cut_z=-0.178 -D head_scale=42 -D bottom_z=-3.5 -o vehicle/deco_eagle_head.stl tools/cut_head.scad

# README pictures, kept in the repo (unlike build/): the vehicle with the heads of
# vehicle/assembly_preview.scad, the controller, the five heads and the five mascots.
# The two strips need ImageMagick.
ANIMALS := bull shark tiger rhino eagle

docs: docs/images/vehicle.png docs/images/controller.png docs/images/heads.png docs/images/mascots.png

docs/images/vehicle.png: vehicle/assembly_preview.scad
	$(OPENSCAD) --camera=$(VIEW_front) $(VIEW_OPTS) -o $@ $<

# From the front: the buttons and the engraved mascot.
docs/images/controller.png: controller/assembly_preview.scad
	$(OPENSCAD) --camera=0,0,0,50,0,200,0 $(VIEW_OPTS) -o $@ $<

$(BUILD)/docs/head_%.png: docs/gallery.scad vehicle/deco_%.scad
	@mkdir -p $(@D)
	$(OPENSCAD) --render -D 'what="head"' -D 'name="$*"' --camera=0,0,0,70,0,140,0 $(VIEW_OPTS) -o $@ $<

$(BUILD)/docs/mascot_%.png: docs/gallery.scad lib/controller_mascots.scad
	@mkdir -p $(@D)
	$(OPENSCAD) -D 'what="mascot"' -D 'name="$*"' --camera=0,0,0,0,0,0,0 --projection=o $(VIEW_OPTS) -o $@ $<

docs/images/heads.png docs/images/mascots.png: docs/images/%s.png: $(foreach a,$(ANIMALS),$(BUILD)/docs/%_$(a).png)
	montage -trim $^ -tile 5x1 -geometry 360x360+12+12 -depth 8 PNG8:$@

clean:
	rm -rf $(BUILD)

-include $(wildcard $(BUILD)/*/*.d)
