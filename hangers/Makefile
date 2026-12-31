# ============================================================
# hangers/Makefile — export the shoulder pads and the suit hanger.
#
#   make                    # one hanger's pads -> pads.3mf
#   make pads               # the same
#   make fit                # three-slice fit test -> fit.3mf (print first)
#   make suit_hanger        # the full printed hanger -> suit_hanger.3mf
#   make renders            # assembly, plate and fit PNGs -> renders/
#   make clean              # delete pads.3mf and fit.3mf
#
# Same rules as the root Makefile (which only globs the repo root, so
# it never sees this folder):
#   * every export ALWAYS re-runs — a skipped export means printing
#     yesterday's geometry;
#   * each piece is its own object in the 3MF (make_separate_3mf.py);
#   * every 3MF is sliced by OrcaSlicer (../orca_check.py), which prints
#     the presets, time and filament, and fails the export (deleting the
#     3MF) on any slicer warning. The presets are the `// ORCA:` lines in
#     the model. CHECK=0 skips it; `make -j2 pads fit` slices both at once;
#   * 3MFs are gitignored repo-wide. If you saved a slicer project over
#     one of these names, build elsewhere: make OUTDIR=/tmp/hangers
#
# suit_hanger.3mf may be a saved slicer project. `make suit_hanger`
# overwrites it, so give it an OUTDIR; `make clean` leaves it alone.
#
# Design record of the pads: PLAN.md.
# ============================================================

OPENSCAD ?= openscad
EXPORT   := ../make_separate_3mf.py
SLICE    := ../orca_check.py
CHECK    ?= 1
OUTDIR   ?= .
RENDERS  ?= renders

PAD      := shoulder_pad.scad
VIEWS    := assembly plate fit
PNGS     := $(addprefix $(RENDERS)/,$(addsuffix .png,$(VIEWS)))

# Model per target, its `part` (suit_hanger has none: it uses the file's
# own defaults) and its object names (none: "pads 1", "pads 2", ...).
SCAD_pads        := $(PAD)
SCAD_fit         := $(PAD)
SCAD_suit_hanger := suit_hanger.scad
PART_pads        := plate
PART_fit         := fit
NAMES_fit        := fit 1 groove,fit 2 grooves,fit 3 grooves

# Camera per render: eye x,y,z,centre x,y,z. The assembly is a preview
# (colours); the plate and the fit test are full renders.
CAM_assembly := 250,-900,300,0,0,-20
CAM_plate    := 380,-620,430,0,0,100
CAM_fit      := 110,190,150,0,0,8

.PHONY: all pads fit suit_hanger renders clean FORCE
.DELETE_ON_ERROR:

all: pads

pads fit suit_hanger: %: $(OUTDIR)/%.3mf
	@:

FORCE:

$(OUTDIR)/%.3mf: $(EXPORT) $(SLICE) FORCE | $(OUTDIR)
	$(EXPORT) $(SCAD_$*) $@ --openscad $(OPENSCAD) $(if $(PART_$*),-D part=$(PART_$*)) $(if $(NAMES_$*),--names "$(NAMES_$*)")
	$(if $(filter 1,$(CHECK)),$(SLICE) $@ --scad $(SCAD_$*))

$(OUTDIR):
	mkdir -p $@

renders: $(PNGS)

# (the folder is made in the recipe: a `renders` dir target would clash
# with the phony `renders` goal above). --render takes an optional
# argument, so it must come before -o, never right before $(PAD).
$(RENDERS)/%.png: $(PAD) FORCE
	@mkdir -p $(@D)
	$(OPENSCAD) $(if $(filter plate fit,$*),--render) -o $@ -D 'part="$*"' \
	    --imgsize=1600,1200 --colorscheme=Tomorrow --camera=$(CAM_$*) $(PAD)

clean:
	rm -f $(OUTDIR)/pads.3mf $(OUTDIR)/fit.3mf
