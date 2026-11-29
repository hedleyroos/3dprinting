# ============================================================
# lamp_shade/Makefile — export the B22 bedside lamp shade's parts.
#
#   make gauges        # 4 holder-thread test rings -> gauges.3mf (print FIRST)
#   make hub           # the threaded hub -> hub.3mf
#   make coupon        # the bottom of the globe, a test print -> coupon.3mf
#   make globe         # the lattice globe at the file's density -> globe.3mf
#   make globe_48      # ...or one density by name: globe_48 | globe_56 | globe_64
#   make variants      # all three densities, sliced (make -j3 variants)
#   make canary        # globe + a floating cube: MUST FAIL the Orca check
#   make renders       # PNGs -> renders/
#   make clean         # delete the exported 3MFs
#
# Same rules as ../Makefile and ../medicine/Makefile:
#   * every export ALWAYS re-runs; a skipped export means printing
#     yesterday's geometry;
#   * the objects are named in the 3MF (make_separate_3mf.py);
#   * every 3MF is sliced by OrcaSlicer (../orca_check.py), which prints
#     the presets, time and filament, and fails the export (deleting the
#     3MF) on any slicer warning. The presets are the `// ORCA:` lines in
#     lamp_shade.scad, which are the GLOBE's; the thread parts add their
#     own on top (SET_* below; later --set words win). CHECK=0 skips it.
#   * 3MFs are gitignored repo-wide. If you saved a slicer project over
#     one of these names, build elsewhere: make OUTDIR=/tmp/lamp
#
# THE CANARY. On a lattice, Orca's support check can switch itself off
# (after 30 s, or once a layer has more than 100 overhang areas) and
# then passes everything. `make canary` slices the globe plus one
# deliberately floating cube and requires Orca to FAIL it. If the
# canary passes, a clean `make globe` proves nothing.
# ============================================================

OPENSCAD ?= /usr/local/bin/openscad
EXPORT   := ../make_separate_3mf.py
SLICE    := ../orca_check.py
CHECK    ?= 1
SCAD     := lamp_shade.scad
OUTDIR   ?= .
RENDERS  := renders

# The thread parts print fine and strong: 0.12 mm layers, 4 walls,
# 40 % infill. The layer height is set by key as well as by the preset,
# because only keys travel in the 3MF. No brim: the scad's 8 mm brim
# is for the tall globe.
# No ironing (the Detail preset irons top faces): it would blur the
# gauge labels, and the hub's top faces are hidden under the globe's
# neck. It never touches the thread flanks, so the fit is the same.
DETAIL   := --set 'process=0.12mm Detail @Q2 0.4' --set layer_height=0.12 --set wall_loops=4 \
            --set sparse_infill_density=40% --set brim_type=no_brim \
            --set 'ironing_type=no ironing'
SET_gauges := $(DETAIL)
SET_hub    := $(DETAIL)

# Object names on the plate, in the order the scad emits them.
NAMES_gauges := gauge 1.0,gauge 1.25,gauge 1.5,gauge 1.75
NAMES_hub    := hub
NAMES_coupon := globe coupon
NAMES_globe  := globe

PARTS    := gauges hub coupon globe
DENSITY  := 48 56 64
VARIANTS := $(addprefix globe_,$(DENSITY))

# Renders: eye x,y,z, centre x,y,z. The three globe variants share one
# camera so they compare like for like.
VIEWS    := assembly gauges hub $(VARIANTS) lattice $(addprefix lattice_,$(DENSITY))
PNGS     := $(addprefix $(RENDERS)/,$(addsuffix .png,$(VIEWS)))
CAM_globe   := 370,-470,280,0,0,92
CAM_assembly := 430,-600,290,0,0,75
CAM_gauges  := 95,-140,125,0,0,0
CAM_hub     := 115,-160,125,0,0,4
CAM_lattice := 0,330,120,0,0,100

.PHONY: all variants canary renders clean FORCE $(PARTS) $(VARIANTS)
.DELETE_ON_ERROR:

all: $(addprefix $(OUTDIR)/,$(addsuffix .3mf,$(PARTS)))

variants: $(addprefix $(OUTDIR)/,$(addsuffix .3mf,$(VARIANTS)))

$(PARTS) $(VARIANTS): %: $(OUTDIR)/%.3mf
	@:

FORCE:

$(OUTDIR)/%.3mf: $(SCAD) $(EXPORT) $(SLICE) FORCE | $(OUTDIR)
	$(EXPORT) $(SCAD) $@ --openscad $(OPENSCAD) -D part=$* --names "$(NAMES_$*)"
	$(if $(filter 1,$(CHECK)),$(SLICE) $@ --scad $(SCAD) $(SET_$*))

# (make picks the rule with the shorter stem, so globe_48.3mf comes
# here, with stem 48)
$(OUTDIR)/globe_%.3mf: $(SCAD) $(EXPORT) $(SLICE) FORCE | $(OUTDIR)
	$(EXPORT) $(SCAD) $@ --openscad $(OPENSCAD) -D part=globe -D density=$* \
	    --names "globe $*"
	$(if $(filter 1,$(CHECK)),$(SLICE) $@ --scad $(SCAD))

# Inverted: passing the check is the failure. Exit status 1 with a
# slicer WARNING is the only good outcome (2 = bad settings, and an
# Orca that can't be found "passes" with status 0). The 3MF is never
# kept: it isn't printable.
canary: FORCE | $(OUTDIR)
ifeq ($(CHECK),1)
	$(EXPORT) $(SCAD) $(OUTDIR)/canary.3mf --openscad $(OPENSCAD) -D part=canary --names canary
	@$(SLICE) $(OUTDIR)/canary.3mf --scad $(SCAD) > $(OUTDIR)/canary.log 2>&1; rc=$$?; \
	cat $(OUTDIR)/canary.log; \
	if [ $$rc -eq 1 ] && grep -q 'slicer    WARNING' $(OUTDIR)/canary.log; then \
	    echo "canary: FAILED the Orca check, as it must. Orca is still checking the globe."; \
	    rm -f $(OUTDIR)/canary.3mf $(OUTDIR)/canary.log; \
	else \
	    echo "canary: Orca did NOT flag the floating cube. Its verdict on the globe means nothing;"; \
	    echo "        rely on the scad's asserts, the facet scan and the coupon."; \
	    rm -f $(OUTDIR)/canary.3mf $(OUTDIR)/canary.log; exit 1; \
	fi
else
	@echo "canary: skipped (CHECK=0); it only means something with the Orca check on"
endif

$(OUTDIR):
	mkdir -p $@

renders: $(PNGS)

# (the folder is made in the recipe: a `renders` dir target would clash
# with the phony `renders` goal above). --render takes an optional
# argument, so it must come before -o, never right before $(SCAD).
$(RENDERS)/globe_%.png: $(SCAD) FORCE
	@mkdir -p $(@D)
	$(OPENSCAD) --render -o $@ -D 'part="globe"' -D density=$* \
	    --imgsize=1600,1200 --colorscheme=Tomorrow --camera=$(CAM_globe) $(SCAD)

# Lattice close-up: only the half facing the camera (sector=180), so the
# far side doesn't show through the cells. One per density, same camera.
$(RENDERS)/lattice.png: $(RENDERS)/lattice_56.png
	cp $< $@

$(RENDERS)/lattice_%.png: $(SCAD) FORCE
	@mkdir -p $(@D)
	$(OPENSCAD) --render -o $@ -D 'part="sector"' -D sector=180 -D density=$* \
	    --imgsize=1600,1200 --colorscheme=Tomorrow --camera=$(CAM_lattice) $(SCAD)

$(RENDERS)/%.png: $(SCAD) FORCE
	@mkdir -p $(@D)
	$(OPENSCAD) $(if $(filter assembly,$*),,--render) -o $@ -D 'part="$*"' \
	    --imgsize=1600,1200 --colorscheme=Tomorrow --camera=$(CAM_$*) $(SCAD)

clean:
	rm -f $(addprefix $(OUTDIR)/,$(addsuffix .3mf,$(PARTS) $(VARIANTS) canary))
