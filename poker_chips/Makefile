# ============================================================
# poker_chips/Makefile — export the poker chip tray.
#
#   make                    # both 300-chip trays and the lid -> bottom.3mf, top.3mf, lid.3mf
#   make bottom             # only one of them (or: make top, make lid)
#   make fit                # one-channel fit test -> fit.3mf (print first)
#   make gauge              # slice that tests the fit in the box -> gauge.3mf
#   make renders            # a PNG of each part and the stack -> renders/
#   make clean              # delete the exported 3MFs
#
# Same rules as the root Makefile (which only globs the repo root, so
# it never sees this folder):
#   * every export ALWAYS re-runs — a skipped export means printing
#     yesterday's geometry;
#   * the object is named in the 3MF (make_separate_3mf.py);
#   * every 3MF is sliced by OrcaSlicer (../orca_check.py), which prints
#     the presets, time and filament, and fails the export (deleting the
#     3MF) on any slicer warning. The presets are the `// ORCA:` lines in
#     poker_chip_tray.scad. CHECK=0 skips it; `make -j2` slices
#     both trays at once;
#   * 3MFs are gitignored repo-wide. If you saved a slicer project over
#     one of these names, build elsewhere: make OUTDIR=/tmp/chips
#
# Design record: PLAN.md.
# ============================================================

OPENSCAD ?= openscad
EXPORT   := ../make_separate_3mf.py
SLICE    := ../orca_check.py
CHECK    ?= 1
SCAD     := poker_chip_tray.scad
OUTDIR   ?= .
RENDERS  := renders

PARTS    := bottom top lid fit gauge
VIEWS    := assembly bottom top lid fit gauge
PNGS     := $(addprefix $(RENDERS)/,$(addsuffix .png,$(VIEWS)))

# Object name per part, as it shows on the plate (no `&`: it goes
# into the 3MF's XML unescaped).
NAME_bottom := poker chip tray bottom
NAME_top  := poker chip tray top
NAME_lid  := poker chip lid
NAME_fit  := poker chip fit test
NAME_gauge := poker chip tray box gauge

# Camera per render: eye x,y,z,centre x,y,z. The assembly is a preview
# (colours); the others are full renders.
CAM_assembly := 400,-640,400,0,0,55
CAM_bottom   := 280,-470,480,0,0,10
CAM_top      := 280,-470,480,0,0,0
CAM_lid      := 280,-470,480,0,0,0
CAM_fit      := 130,-170,170,0,0,8
CAM_gauge    := 0,-200,420,0,0,0

.PHONY: all renders clean FORCE $(PARTS)
.DELETE_ON_ERROR:

all: $(OUTDIR)/bottom.3mf $(OUTDIR)/top.3mf $(OUTDIR)/lid.3mf

$(PARTS): %: $(OUTDIR)/%.3mf
	@:

FORCE:

$(OUTDIR)/%.3mf: $(SCAD) $(EXPORT) $(SLICE) FORCE | $(OUTDIR)
	$(EXPORT) $(SCAD) $@ --openscad $(OPENSCAD) -D part=$* --names "$(NAME_$*)"
	$(if $(filter 1,$(CHECK)),$(SLICE) $@ --scad $(SCAD))

$(OUTDIR):
	mkdir -p $@

renders: $(PNGS)

# (the folder is made in the recipe: a `renders` dir target would clash
# with the phony `renders` goal above). --render takes an optional
# argument, so it must come before -o, never right before $(SCAD).
$(RENDERS)/%.png: $(SCAD) FORCE
	@mkdir -p $(@D)
	$(OPENSCAD) $(if $(filter $(PARTS),$*),--render) -o $@ -D 'part="$*"' \
	    --imgsize=1600,1200 --colorscheme=Tomorrow --camera=$(CAM_$*) $(SCAD)

clean:
	rm -f $(addprefix $(OUTDIR)/,$(addsuffix .3mf,$(PARTS)))
