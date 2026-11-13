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
GUN_BLOCK_VIEWS := $(BUILD)/vehicle/gun_block_hooks.png $(BUILD)/vehicle/gun_block_front.png

.PHONY: all stl png pcb clean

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

pcb:
	$(PYTHON) tools/brd2scad.py ../eagle/ir_remote_controlled_veh.brd pcb_vehicle lib/pcb_vehicle.scad
	$(PYTHON) tools/brd2scad.py ../eagle/remote_controller.brd pcb_controller lib/pcb_controller.scad

clean:
	rm -rf $(BUILD)

-include $(wildcard $(BUILD)/*/*.d)
