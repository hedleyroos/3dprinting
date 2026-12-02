# Lamp shade 2: MODERN MACHINE's "Twisted Pendant Lamp", replicated in SCAD as a cylinder

This file is the handoff. It was first written in the planning sessions of 2026-12-01 and 2026-12-02 and
rewritten on 2026-12-02 after the build session.

**State: the drum is modelled and passes every check at 0.20 and 0.12 mm. Nothing is printed.** The
model is `drum_shade.scad`; `make drum` writes `drum.3mf`. Its height on the lamp is set (`z_b = −50`,
the user's numbers, below).

**The user's verdict on the look, 2026-12-02:** "Looks fine. We can refine further during
implementation." So the design stands, and refinements are welcome as the work goes on.

## What the user wants

Their words, in order:

1. The printed globe (`PLAN.md`) "looked too much like an old lady lamp". They want a modern shade.
2. "A classic cylinder, open at the top and the bottom", with "struts to reach the central hub".
3. "The struts must not be flush with the bottom of the cylinder. Put the struts higher, and the lamp as a
   whole will sit lower."
4. "You may keep the mechanism where the globe screws into the base. We are basically designing a fancier
   globe. Make it 250mm diameter, 250mm high."
5. About the pattern, on seeing `ref/inspiration_pendant.png`:
   - "I like this pattern. Use this for my cylinder."
   - "The walls themselves are also complex, in that they are effectively 3D, and have organic patterns
     on the inside as well."
   - "I like the ribs."
6. "I want you to recreate the image I pasted. Get as close as possible, but of course as a cylinder.
   **Ignore filament cost. I care only about design.**"
7. 2026-12-02: "**Start from scratch. I need this replicated in scad.**"
8. 2026-12-02, on its height: "let's say for now that lamp height above the hub is 20cm, and below is
   5cm. we can always adjust. if you do this i know it will all fit." So `z_b = −50` (the drum's bottom
   edge 50 mm below the shoulder ring the hub sits on, its top 200 mm above); no measurements needed.
9. 2026-12-02: "We can print those struts horizontal, and use supports." An option they offered when told
   the struts must climb at 50–64°. Not taken: at −50 the sloped struts print without supports. Raise it
   again if a future `z_b` leaves no row that works, or if they want flat struts for the look.
10. Layer height: "i'll print at either 0.12 or 0.2 mm". Both pass; the choice is still theirs.
11. 2026-12-02, on seeing it pass: "this looks great. can we remove the solid ring that caps the top
    edge, so it looks like the bottom edge as well?" Done: both edges are rows of points. In print the
    top points stand on a thin bed ring, cut off afterwards (see "Why it prints").
12. 2026-12-02: "Please check that the inner "ribs" are also rounded like the outer ribs. It completes the
    organic look." They weren't (a flat 4.4 mm face with square corners); now they are (`crest_in`).
13. 2026-12-02: "commit it. then, check for any more sharp edges. we want to eliminate sharp edges where
    it makes sense." Committed (b9740ca). Then rounded: the bottom points' tips, the strands' outward
    edges, the struts' and the collar openings' edges, and the neck's mouth. Left: the top points' ends
    (flat on the bed ring, cut and sanded after printing) and the cells' pointed tips (the design).

**Rejected; do not revisit:**
- Giger concepts (vertebrae and ribcage, woven hoses, rolling ribbons);
- a thin two-layer strand lattice;
- "deep ridges" (`renders/drum_ridge_prototype.scad`): the user answered it with "start from scratch".

## The original

- **Name:** "Twisted Pendant Lamp by MODERN MACHINE", on MyMiniFactory (object 525338), Thangs, Cults3D
  and Etsy. It is sold and licensed for personal use, so there is no free model.
  - Ours is our own geometry in its style, for the user's own lamp. It is not something to publish.
- **Size:** 221.69 × 221.21 × 152.51 mm. E26/E27. FDM, **no supports**, about 40 h.
- **Photos:** the user saved six on 2026-12-02; they are in `ref/twisted/`. The model sites block
  automated browsers, so more views can only come from the user.

### What the photos show

- **The print in progress** (`10937…jpg`): it prints collar down, growing as a bowl. The flat tops of the
  strands are wedges: the ribs are **deep blades**, not round rods.
- **Outside** (`DSC00886`, `DSC00888`): fat, round rib crests. The cells are leaning lens shapes, pointed
  at both ends, staggered like bricks, so every joint is a Y with webbing in its crook.
  - Both sides of a cell lean the same way. One runs at 35–45° from horizontal, the other at 65–80°.
  - Through a cell you see the blade's flank on one side and the opening, offset, on the other.
  - Some cells are split by thinner ribs, and some show a finer strand deep inside.
- **Inside** (`10940`, `10943`): the blades' inner edges are thin (about 3 mm) and form the same pattern,
  displaced from the outer one. Round the collar the web is a ring of pointed openings.
- **Edges:** pointed arches under a solid collar at the top; a row of points at the bottom.

**The "tilted tunnels through a thick shell" idea of the planning sessions was half right.** The wall is
blades with air between, and each cell is a slanted tube; but the tube does not narrow to a small hole.

## What is built: `drum_shade.scad`

Standalone, in the repo's structure. Its header explains the frames and the method; read it first.

- **Wall.** A solid shell, 13 mm deep, with every cell cut through it as a slanted tube (a polyhedron on
  true cylinders). What is left are the blades: crest 6.8 mm wide and round; the inner edge is
  rounded the same way, a smaller bead over the last 2 mm (`crest_in`), from about 4.9 mm wide.
  - 24 cells round × 5 rows, centred so that both edges get the same points. A cell's side runs at 35°, then 62°, then 90°; the outline is one smooth
    curve. Joints are jittered along the 35° ribs, which keeps those ribs' slope.
  - 20 % of the cells are split by a thinner rib; 42 % carry a strand deep inside (the "second layer"),
    its outward edges rounded like a crest (`strand_r`).
  - Both edges: 24 points, 12.1 mm high. The bottom ones end in round tips (`tip_cut`: at each depth an
    elliptical tip fitted to the point's actual flanks; also where the slant lifts a point off the bottom
    plane, which used to leave a knife edge). The top ones end flat, for the bed ring. They are the cells beyond the last
    row each way, opened out to the edge ("notches"); the top ones are the bottom ones turned half round.
    The point height follows from the rows (`tooth`, derived; `tooth_min` = 8).
- **Why it prints.** Upside down, on the tips of the top points. Bare tips would be 24 islands 2.4 mm
  wide: a poor footing for a 35 h print, and Orca flags any first-layer island under 6 mm across as a
  "sharp tail". So they stand on a **bed ring** (0.6 mm thick, from 5 mm inside the wall to 1 mm
  outside, joined to every tip), which is cut off after printing: flush cutters at each tip, then sand
  the ends flat. The notches between the points close over as arches about 35 mm up, like every cell,
  with the same tip relief. The ring is only in the print parts (`drum`, `band`, `canary`,
  `wallprint`), not in `drumuse`, `wall` or `assembly`. A rib at 35° alone would not print; but its blade is a
  plate that also holds the slant (the tube's inner end is 9.5 mm higher and 7 mm round the drum), so its
  down-facing face is at 50°. `slant_z` must stay positive, or the round crests get a shallow underside.
- **Mount.** The globe's neck and thread, copied from `lamp_shade.scad`, in phase with the hub's.
  - Six struts sweep from the neck up and out at 56.8° to row 4 of the wall (at `z_b = −50`). Each lands
    on an upright rib that is made 3 mm wider and exactly vertical for it.
  - Round the neck the struts widen into a six-petal collar: the openings close as pointed arches, which
    is what lets the collar print.
  - The edges of the struts and the collar's openings are rounded (`strut_r`, in 5 steps cut next to each
    face; finer steps left loose slivers, so they are left out), and so is the neck mouth's outer edge.
  - The strut row is chosen automatically from `z_b`: the lowest row whose struts climb at 50° or more
    and whose edges, once swept, still climb at `e_min + 1` (`row_ok`).
- **Parts:** `assembly`, `drum` (print orientation), `band` (test print), `canary`, `drumuse`, `wall`,
  `wallprint`, `struts`, `hubfit`, `bulbfit`.

### Verified on 2026-12-02, at `z_b = −50`, with points at both edges, the bed ring and the edges rounded

| Check | Result |
|---|---|
| `make drum` (Orca, 0.20 mm, 3 walls, no brim) | passes: **34 h 59 min, 787 g** (about 10 g of it the ring) |
| `make drum LAYER=0.12` | passes: **54 h 34 min, 804 g** |
| `make band` (first 70 mm of the print, 100° of it, with its piece of ring) | passes: 2 h 46 min, 67 g; at 0.12, 4 h 15 min, 68 g |
| `make drum_canary` | fails, as it must |
| Other seeds: 12 at 0.20, 13 at 0.12 | pass (and with the top rim, all 9 seed/layer cases tried passed) |
| `renders/overhang_scan.py` on the print STL | 97.1 % of the down-facing area at 45° or steeper |
| `renders/floating_scan.py` on the print STL | no solid starts in mid-air |
| `part="hubfit"`, `part="bulbfit"` | both empty: clear of the hub, and of the bulb by 10 mm |
| Loose pieces in the print STL (`drum`) | one piece (the struts' rounding once left 61 slivers; see above) |

The 2.9 % under 45° (5767 mm²) is the tips of the cells' arches (a few mm² each), thread facets, which
a facet scan reads as shallow when they are not, and, since the inner edges were rounded (+1762 mm², all
between 35° and 45°), the rounded inner edge of the 35° ribs on its lower side in print. An edge that
climbs at 35° can't be rounded without passing through 35° there; the strip is about 1 mm wide. The
user asked for the round inner edges ("It completes the organic look"), 2026-12-02; the test band shows
how that strip prints. (At −25 with the straight relief, 0.16 mm also
passed, in 42 h 04 min; not re-sliced since.)

### Things learned the hard way

- **Orca's "floating regions" does not only mean floating.** It flags an island of a layer that does not
  touch the layer below *after everything narrower than one line (0.42 mm) is dropped from both*. So a
  part resting on a sliver counts. Source: `TreeSupport.cpp`, `detect_overhangs`.
  - It fired at 2 cell tips of 144, and at different ones for every seed. Cause: the two blades beside a
    tip closed first at the inner surface, as thin wedges. Fix: the `relief` parameters cut the tip back
    at the inner edge, so it closes inside the wall first.
  - **The straight relief left a sharp peak, and that was the next trap** (found 2026-12-02 when
    `z_b = −50` moved the struts to row 4). Along the wall's depth the arch top peaked where the relief
    began, 10.8 mm deep; in print it closed there as two thin cusps meeting mid-slot (seen in the
    G-code), and Orca flagged one tip in most cases. Seeds were a lottery: 3 of 12 seed/layer cases
    passed, none at both 0.12 and 0.20. The relief now starts level and deepens as a square curve
    (`relief_e`, sampled at 7 depths), which rounds the peak: every case tried passes.
  - After any change to the pattern, run `make drum` at both layer heights. If it warns, locate the
    spot before trying seeds (below).
- **Do not bisect an Orca warning by slicing a slab cut from the model.** Orca treats every small island
  of the first layer as suspect, and a cut slab starts with dozens. It sent me the wrong way for an hour.
- To find where Orca objects: slice with `enable_support=1 support_threshold_angle=3` and read where the
  support columns end in the G-code. `orca_check.py` arranges with rotations, which scrambles the angle.
  To get the angle too, run it from a wrapper that imports `orca_check`, sets `arrange_words` to return
  `["--arrange", "1"]` and keeps the temp folder; the G-code is then the print STL only moved (y is
  mirrored against the drum frame: angle in use = −angle on the bed). Check it on the struts' angles.
  Then a scratch `.scad` that `include`s the model can echo which cell tip or strand end is there.
- `floating_scan.py` found two real faults that the facet scan could not: strut feet hanging 1 mm off
  their ribs, and a crescent left between the struts by a straight-chord polygon.
- **`../orca_check.py` was changed** (one line, with a comment): the re-slice that proves the rewritten
  3MF now arranges the plate again. Without it Orca's command line rejects any part 248 mm or wider on the
  Q2 as "not fully inside the print volume", because of the profile's excluded front-left corner.
  - The same may show in the Orca window. If the drum is drawn as outside the plate, move it 2 mm right.
- **`../orca_check.py` was changed again** (2026-12-02, a few lines, with a comment): that re-slice arranges
  but no longer turns the part. The exported 3MF already holds the arranged orientation; turning the
  band (a 100° arc) again changed its infill and failed the proof by 1.2 % of the grams, falsely. Checked
  on the band, the drum and the hub (`lamp_shade.scad`): all prove the same.

## How close is it?

`renders/drum_vs_photo.png` puts four of the user's photos beside the drum. `make drum_renders` remakes
the drum's side of it.

- **Carried over:** the twist, lens cells with pointed tips, Y joints, deep blades with fat crests, the
  displaced inner pattern, split cells and inner strands, the pointed bottom edge, a petalled collar.
- **Different:** the drum is bolder and more regular. The original's ribs are finer and its cells vary
  more in size. In a white render the blade flanks read as wide bands; in black PLA+ they should recede.
- Knobs, all in the file's Customizer groups: `Nc` and `Lb` (cell size), `rib_w`, `w_var`, `jit`,
  `split_p`, `strand_p`, `slant_x` / `slant_z` (how much flank shows), `seed`.

## Next steps

1. **Done 2026-12-02: the drum's height on the lamp.** The user chose it without measuring (item 8 under
   "What the user wants"): `z_b = −50`. `base_top_z` and `base_w` are still placeholders, used only by the
   assembly phantom and one assert; the user says the base fits. If they ever want it adjusted:
   - **Which `z_b` works (evaluated at every mm, with the points at both edges):** −3 to −67. Struts on
     row 3 down to −26, row 4 from −27. Above −3 the neck hangs below the bottom edge; below −67 even
     row 4, the top whole row, is too shallow for them.
   - Before a fix that day, −30 to −41 failed (and −71 to −83, beyond the rim limit anyway): the row
     chooser took any strut of 50° or more, but the sweep makes the strut's edges about 4° shallower, and
     the assert then rejected the row. The chooser now applies the assert's own test (`row_ok`).
   - Changing `z_b` can move the struts to another row, and that changes the wall (the joints the struts
     land on are pinned and widened). So re-run `make drum` at both layer heights, `make drum_canary`,
     `make band`, and the `hubfit` and `bulbfit` parts.
   - The base only constrains `z_b` if it is wider than about 150 mm (`R − D` must clear its corners).
2. **Any refinements the user asks for.** The knobs are listed under "How close is it?". Show a render
   beside the photo for each one, and re-run `make drum` and `make drum_canary`.
3. **The user picks the layer height, 0.12 or 0.20** (table above), then prints the band first. The band
   shows whether the 50° blade faces and the arch tips come out clean at that height, and now also
   whether the bed ring holds the top points down and cuts away cleanly. `make band` and
   `make drum` give 0.20 (the scad's value); for 0.12, `make band LAYER=0.12` and `make drum LAYER=0.12`
   (the layer height travels in the 3MF). If they settle on 0.12, change the `ORCA:` line's
   `layer_height` and the header's numbers to match.
4. Print `drum.3mf`: 34 h 59 min at 0.20 mm, 54 h 34 min at 0.12. Then cut the 24 top points free of
   the bed ring and sand their ends.
5. Not done: `drum_shade.scad`, the Makefile change and `orca_check.py` are uncommitted. Commit only
   when the user asks.
