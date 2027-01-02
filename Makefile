# ============================================================
# Export every model to a 3MF, predictably.
#
#   make drawer_divider      # export one model
#   make                     # export every model
#   make list                # show the part each model exports as
#   make clean               # delete the exported 3MFs
#   make flap_door_set       # two hinges and the latch on one plate
#
# Name a model on its own — `make drawer_divider` — or name the file,
# `make drawer_divider.3mf`. Either way the export ALWAYS re-runs: the
# 3MF you get is built from the .scad as it is right now, never a
# leftover from an earlier run. Nothing is ever reported "up to date".
# The whole repo exports in a couple of seconds, so there is nothing
# to gain from skipping work and plenty to lose from printing a stale
# plate.
#
# Every piece the chosen part renders arrives as its own object on the
# plate, so you can arrange and configure them independently. (If you
# instead want several pieces fused into ONE object with per-part
# filament — a two-colour print of a single thing — that is what
# make_multipart_3mf.py is for.)
#
# Each model is exported with make_separate_3mf.py, which runs
# openscad --enable=lazy-union so the top-level objects stay SEPARATE
# objects on the plate instead of being unioned into one mesh.
#
# SLICER CHECK
# Every export is then sliced by OrcaSlicer (orca_check.py), which
# prints the presets to use, the estimated time and filament, and any
# warning Orca has ("floating regions", "large overhangs", ...). A
# warning fails the export and the 3MF is deleted, like any failed
# export. The presets come from the model's own `// ORCA:` header lines
# (see orca_check.py); a model without them is sliced with the
# everyday defaults, and the report says so.
#
# A 3MF that passes is rewritten to carry what the MODEL needs: the
# ORCA line's walls, brim, infill, layer height... on each object, and
# the aux-fan speed the check picks as a layer G-code marker. It holds
# no preset names, so it opens with whatever printer, filament and
# process are selected, yours or anyone's. CHECK=0 skips the check and
# leaves a plain, geometry-only 3MF.
#
# Slicing takes seconds to a minute or two per model, so for the whole
# repo run several at once, or skip the check for a quick export:
#
#   make -j4                 # every model, four slicing at a time
#   make CHECK=0 drawer_divider
#
# orca_check.py finds OrcaSlicer itself; ORCA=/path/to/OrcaSlicer
# points it at another build.
#
# WHICH PART GETS EXPORTED
# Most models have a `part` variable selecting what renders, and the
# value that means "the print layout" differs from file to file —
# printplate, plate, exploded, print, jig, cushion... The table below
# pins one value per model so an export is reproducible instead of
# depending on whatever the file was last left set to.
#
# A model with no entry is exported with no -D at all, so it uses its
# own default. Add a line here when you want a different one, or
# override for a single run without editing anything:
#
#   make PART_drawer_divider=left drawer_divider.3mf
#
# NOTE: the 3MFs land next to the .scad files, which is where this
# repo already keeps them (they are gitignored). If you have saved a
# SLICER project over one of these names, `make` will overwrite it —
# build somewhere else instead:
#
#   make OUTDIR=/tmp/plates
# ============================================================

OPENSCAD ?= openscad
EXPORT   := ./make_separate_3mf.py
SLICE    := ./orca_check.py
PLATE    := ./make_plate_3mf.py
CHECK    ?= 1
OUTDIR   ?= .

# ------------------------------------------------------------
# Per-model part selection
# ------------------------------------------------------------
PART_avo_seed_rings           := plate
PART_beam_corner_jig          := jig
PART_butt_hinge_3.8           := exploded
PART_champagne_bottle_tray    := cushion
PART_door_clip_latch          := exploded
PART_flap_door_hinge          := exploded
PART_drawer_divider           := exploded
PART_epoxy_spike_stand        := printplate
PART_ginos                    := printplate
PART_handbag_scroll_hook      := print
PART_headboard_frame_brackets := printplate
PART_knuckleduster            := print
PART_logo_print               := body
PART_logo_test                := body
PART_magnet_pill_container    := exploded
PART_mesh_box                 := exploded
PART_mesh_box_eco             := exploded
PART_mesh_box_lattice         := exploded
PART_mesh_box_rounded_sliced  := exploded
PART_orthotic_insole          := printplate
PART_rpi5_case                := printplate
PART_saw_guide_jig            := printplate
PART_serpentine_egg_dispenser := exploded
PART_single_egg_dispenser     := plate
PART_socket_cover_solid       := exploded
PART_vacuum_crevice_nozzle    := plate
PART_wine_bottle_tray         := cushion
PART_wineglass_cage           := print

# ------------------------------------------------------------
# Rules
# ------------------------------------------------------------
SCAD    := $(wildcard *.scad)
MODELS  := $(basename $(SCAD))
TARGETS := $(addprefix $(OUTDIR)/,$(addsuffix .3mf,$(MODELS)))

# The part for model $(1), empty when the table has no entry.
part = $(PART_$(1))

.PHONY: all list clean FORCE flap_door_set $(MODELS)
.DELETE_ON_ERROR:   # a failed export or slicer check must not leave a 3MF behind

all: $(TARGETS)

# `make drawer_divider` — the bare model name builds that model's 3MF.
$(MODELS): %: $(OUTDIR)/%.3mf
	@:

# FORCE has no recipe and is phony, so it is never satisfied and this
# rule fires every time. That is deliberate: an export is cheap and a
# silently skipped one means printing yesterday's geometry.
FORCE:

$(OUTDIR)/%.3mf: %.scad $(EXPORT) $(SLICE) FORCE | $(OUTDIR)
	$(EXPORT) $< $@ --openscad $(OPENSCAD) $(if $(call part,$*),-D part=$(call part,$*))
	$(if $(filter 1,$(CHECK)),$(SLICE) $@ --scad $<)

# Everything for one flap door on a single plate: two hinges and a latch. Not part
# of `make all`. Both models must keep the same `// ORCA:` lines, because the check
# reads them from the hinge. arrange=0 keeps the parts well apart. The plain exports
# it is made from stay in plate_parts/.
flap_door_set: $(OUTDIR)/flap_door_set.3mf
	@:

$(OUTDIR)/flap_door_set.3mf: flap_door_hinge.scad door_clip_latch.scad $(EXPORT) $(PLATE) $(SLICE) FORCE | $(OUTDIR)
	mkdir -p $(OUTDIR)/plate_parts
	$(EXPORT) flap_door_hinge.scad $(OUTDIR)/plate_parts/hinge.3mf --openscad $(OPENSCAD) -D part=exploded \
		--names "hinge cabinet leaf,hinge door leaf,hinge pin"
	$(EXPORT) door_clip_latch.scad $(OUTDIR)/plate_parts/latch.3mf --openscad $(OPENSCAD) -D part=exploded \
		--names "latch clip,latch striker"
	$(PLATE) $@ --gap 20 $(OUTDIR)/plate_parts/hinge.3mf,$(OUTDIR)/plate_parts/hinge.3mf $(OUTDIR)/plate_parts/latch.3mf
	$(if $(filter 1,$(CHECK)),$(SLICE) $@ --scad flap_door_hinge.scad --set arrange=0)

# Only created when OUTDIR is somewhere other than here.
$(OUTDIR):
	mkdir -p $@

list:
	@$(foreach m,$(MODELS),printf '%-32s %s\n' '$(m)' '$(or $(call part,$(m)),(file default))';)

clean:
	rm -f $(TARGETS)
