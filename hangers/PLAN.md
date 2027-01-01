# Plan: wide shoulder pads for the existing plastic hangers

Status: S1, S2, D, H1 and S3 done 2026-12-31. Changed on 2027-01-01 after the user's review: tighter slot, strut walls, rounder
end. Next is the second fit test (below H1), then `hangers/pads.3mf` and H2.

## Context

The user has white plastic hangers whose arms are thin rods. A jacket hangs on a ridge under 8 mm wide, which
marks its shoulders. The goal is a printed pad, about 48 mm wide front to back, that fits over each arm of
the hanger they already own, held with super glue. They want one hanger converted first, more later.

All hanger models move into one new folder, `hangers/`. The only one so far is `suit_hanger.scad`.

## What we know about the hanger

| Item | Value | Source |
|---|---|---|
| Arm width, front to back | 7.5-7.7 mm | user, measured |
| Arm height, top to bottom | 9.6-9.8 mm | user, measured |
| Arm section | round or oval | user |
| Neck corner to the middle of the strut, along the arm | about 161 mm, both arms | photo, scaled to the 205 mm below; the first reading was 180 mm |
| Total width, tip to tip | 425 mm | user, measured |
| Neck corner to outside of bent tip, along the arm | 205 mm, both arms | user, measured (H1) |
| Arm slope | about 27° | photo |
| Material | plastic, type unknown | user |

- "Neck corner" is where the top of the arm meets the hook's stem.
- The **strut** joins the arm from below, near the tip. The photo puts it more than 150 mm from the neck on both arms.
- The neck and the bent tip block both ends of the arm, so a pad must drop on from above.

## Design

One part, used twice per hanger. It is symmetric front to back, so the same pad fits the left and right arm.

**Shape.** A constant cross-section along the arm, closed by a rounded end past the tip. Section coordinates:
`y` is front to back, `h` is up from the top of the arm.

| Parameter | Value | Meaning |
|---|---|---|
| `pad_w` | 48 | front-to-back width, the same as `suit_hanger.scad` |
| `roof` | 4 | material above the arm at the centre |
| `crown_drop` | 6 | how far the curved top falls from centre to edge |
| `edge_h` | 5 | height of the outer edge, rounded so that it leaves no line in the cloth |
| `slot_w` | 7.4 | slot width; the user found the 7.9 mm slot about 0.5 mm too wide |
| `glue_w`, `glue_d` | 3, 0.4 | glue channel along the top of the slot, so that a tight slot does not wipe the glue off |
| `skirt_t` | 3.2 | wall beside the slot at its mouth |
| `skirt_bot` | h = -9 | bottom of the skirts, past the arm's widest point; the arm shows about 0.8 mm below them |
| `strut_from`, `strut_to` | 152, 184 | the strut walls have full depth here, measured from the neck corner; 161 and 180 mm are both covered |
| `strut_bot`, `strut_t` | h = -20, 3.2 | bottom and thickness of the strut walls |
| `strut_slot` | 7.9 | space between the strut walls; this width fitted over the strut in H1 |
| `arm_run` | 205 | neck corner to outside of tip, the user's tape reading |
| `neck_gap` | 8 | the pad starts this far from the neck corner, to clear the hook's lower bend |
| `tip_slack`, `cap` | 2, 3 | free space past the tip, then the closed end |

- Pad length = `arm_run - neck_gap + tip_slack + cap` = 202 mm. The finished hanger is about 435 mm wide.
- The slot is open at the bottom with a half-round top. The strut and the bent tip pass down between the
  skirts. With the oval arm in a parallel slot, this stops the pad from rolling.
- The underside slopes straight from the outer edge to the skirt.
- The outer end has 14 mm corners seen from above (`corner_r`), and 5 mm rounded edges.
- Strut walls: a deeper wall on each side of the slot holds the strut front and back, so that the pad sits square.
- The bed end has a 0.4 mm chamfer, and the slot mouth a 0.8 mm lead-in.

**Fixing.** Super glue only. The jacket's weight presses the pad onto the arm, so the glue only has to stop the pad from lifting.
The hangers may be polypropylene, which super glue barely sticks to, so H2 starts with a glue test.

**Printing.** PLA, standing on the neck end, about 202 mm tall, no supports.
- The wings then bend within the layers, not across them. Lying flat, the crown or the slot would need supports.
- The slot's closed end is a 7.4 mm bridge between two walls. It is the only flat down-facing area allowed.
- Two repo rules were checked and add no part here. The skirts are short and thicken into the body, so they
  are not thin free walls and need no column. The arm supports the pad along its length and no layer lies along
  the slot walls, so no collar is needed.

```
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=outer_only brim_width=8
// ORCA: wall_loops=2 sparse_infill_density=8% sparse_infill_pattern=gyroid arrange=0
```

**Time and grams** (OrcaSlicer, 2026-12-31, brims included, no warnings):

| Plate | Time | Filament |
|---|---|---|
| `fit.3mf`, three slices | 45 min | 18.8 g |
| `pads.3mf`, two pads for one hanger | 2 h 27 min | 70.3 g, so 35 g per pad |

**Values of `part`:**
- `plate`: `n_pads` pads (default 2), looped at the top level of the render section, at least 20 mm apart for the brims.
- `fit`: three 25 mm slices of the pad at the strut, with slots of 7.4, 7.55 and 7.7 mm. Each has
  1, 2 or 3 shallow grooves along the crown to tell them apart. Time and grams are in the table above.
- `assembly`: both pads in colour on a phantom hanger with the 27° slope.
- `clash`: the pad intersected with the largest phantom arm (7.7 × 9.8) and a 7.7 mm thick block below the
  whole arm. Inside the slot, the arm and the block are only as wide as the slot, because it grips the arm on purpose. The block
  is the arm's path as the pad drops on. It also stands for the strut and the bent tip
  wherever they really are. Must be empty.

**Asserts:** pad height ≤ 250; plate plus brims within 270 × 270; the skirts reach at least 2 mm past the arm's widest point.

## Files

| File | Change |
|---|---|
| `hangers/PLAN.md` | this plan |
| `hangers/shoulder_pad.scad` | new, standalone, with the header style of `poker_chips/poker_chip_tray.scad` |
| `hangers/Makefile` | new, modelled on `poker_chips/Makefile`; reuses `../make_separate_3mf.py` and `../orca_check.py` |
| `hangers/suit_hanger.scad` | `git mv` from the root, content unchanged |
| `hangers/suit_hanger.3mf` | plain `mv` from the root (gitignored; may be a saved slicer project, so do not overwrite it) |
| `hangers/ref/hanger.jpg` | the user's photo, about 1500 px wide, **all metadata removed** (phone photos can hold a location) |

- Makefile targets: `make` or `make pads` gives `pads.3mf` from `part=plate`. Also `make fit`, `make suit_hanger`
  (no `-D`, as the root Makefile did), `make renders` and `make clean`.
- The root `Makefile` needs no edit: it lists `*.scad` in the root and has no entry for `suit_hanger`.
- Photo source: `/home/hedley/.claude/uploads/36d172b2-8fa2-4401-bc3e-4e3158fe5f7e/54e9c56d-image.jpg`

## Execution graph

One lane, in the main checkout `/data4/projects/3dprinting`, on `develop`. No worktrees: each step needs the
one before it. S1 and S2 are one subagent each, with `model: "opus"`.

| Step | What | Depends on | Holds | Lane | Host | Effort |
|---|---|---|---|---|---|---|
| P | Write this plan to `hangers/PLAN.md`, commit it alone, push (done 2026-12-31) | - | - | main | this machine | planning session |
| S1 | Move the suit hanger, add the photo, write the model and the Makefile, pass the gates (done 2026-12-31) | P | - | main | this machine | high |
| S2 | Check S1 independently from scratch, fix what is wrong, make and look at the renders, write figures and status into the plan (done 2026-12-31) | S1 | - | main | this machine | high |
| D | If any call needs the user's word, one decision sheet from `~/.claude/templates/decision-page.html`; otherwise none. Report time and grams (done 2026-12-31: no call needed the user's word, so no sheet) | S2 | - | main | this machine | main session |
| H1 | **User:** print `fit.3mf` and do the checks below (done 2026-12-31) | D | printer | - | - | the user's hands |
| S3 | Set `arm_run` and `slot_clear` from H1, re-run the gates, commit, export `pads.3mf` (done 2026-12-31) | H1 | - | main | this machine | small edit, done with the user |
| H2 | **User:** print `pads.3mf`, then fit and glue | S3 | printer | - | - | the user's hands |

**Gates for S1, S2 and S3:**
1. `plate`, `fit`, `assembly` and `clash` run with no `^ERROR` or `^WARNING`.
2. `clash` is empty. Delete the old output first, then expect `Current top level object is empty`.
3. `make fit` and `make pads` pass `orca_check.py` with no warning. Record time and grams.
4. Export `plate` and `fit` as binary STL to the session scratchpad and run `tools/overhang_scan.py` and
   `tools/floating_scan.py`. Only the slot's end bridge, the slope under the strut walls (48°) and the bed chamfer may show.
5. If a pad is over 45 g, stop adding features and report it.
6. S1 and S2 only: `make suit_hanger OUTDIR=<scratchpad>` gives the same result as in the root before the move. If it
   already failed the slicer check there, report that and do not fix it.

**Git:** commit only the paths in the Files table, by name, on `develop`, with messages that start "Hanger pads:" and the
attribution line, then push. All other uncommitted files in the tree are the user's: do not touch them.

**Calls while building:** make them, add them under "Calls made" with the reason and how to undo them, and go on.

## Verification

**H1, with the fit test and the hanger:**

After printing, cut away the brim, **also the thin film inside the slot**. If it stays, the slice cannot drop on.

1. Which slice (1, 2 or 3 grooves) drops over the arm by hand with the least wobble?
2. Does a piece of filament pass through its hole under the arm?
3. Does the slice also sit fully down over the strut? And with its end 8 mm from the neck corner, or does the curve into the
   hook hold it up there? If so, how far from the corner does it sit down?
4. Tape reading on **both** arms, along the arm: from the neck corner to the outermost point of the bent tip. The neck corner is
   where the straight top of the arm would meet the hook's stem without the curve. S3 uses the longer reading.

**H1 results** (2026-12-31):
- Check 1: the slice with 1 groove is best, so `slot_clear` = 0.1.
- Check 3, strut: that slice fits over the strut and lines up easily there.
- Check 4: the straight part of each arm is 180 mm, and 205 mm to the end of the bent tip, so `arm_run` = 205. Two such arms
  plus the neck come to about the measured 425 mm, which the longer photo estimates did not.
- The slice does not get tight anywhere on the arm.
- Not answered: check 3 at 8 mm from the neck corner. The dry fit in H2 shows it. Check 2 fell away with the pins.

**Second fit test, before the pads** (2027-01-01): the slot is now 7.4 mm, and the arm measured 7.5-7.7 mm.
Print `fit.3mf`. 1 groove is 7.4 mm, 2 grooves 7.55 mm, 3 grooves 7.7 mm. Cut the brim out of the slot.
1. Which is the tightest slice that you can push fully down by hand, anywhere along the arm? Set `slot_w` to it.
2. Over the strut: do the walls go down on both sides of it, and does the slice sit fully down?

**H2, fitting:**
1. Glue test: glue a scrap of PLA to the hanger's bottom bar and try to break it off the next day. If it comes off easily, do not
   rely on super glue: choose another way to fix the pads first.
2. Cut away the brim, also inside the slot. Dry-fit both pads and check that each sits fully down at the neck end. Take them off again.
3. Roughen the arm with sandpaper and wipe it with alcohol.
4. Put super glue gel in the slot. Gel fills the gap; thin glue runs out. Press the pad on.
5. After a day, hang the heaviest jacket on it. The pads must not roll, slide or lift.

## Calls made

- **PLA, not ABS** (2026-12-31): the user's choice. The arm carries the load along the whole pad. Undo: change the filament on
  the `ORCA:` line and print the fit test again.
- **Pins as well as glue** (2026-12-31): the plastic is unknown and may not take super glue. Undo: leave the pins out.
  Undone the same day, see the last call.
- **Pads end about 5 mm past the tip** (2026-12-31): the user's choice, after 425 mm turned out to be the real width. Undo:
  raise `cap`.
- **The phantom arm in `clash` has round ends and parallel sides** (2026-12-31, S1): every oval of 7.7 x 9.8 fits inside that
  shape, so it is the hardest arm to clear. Undo: change `arm()` in `shoulder_pad.scad`.
- **The 0.4 mm bed chamfer also goes round the slot** (2026-12-31, S1): the first layers spread a little, and would narrow the slot at
  the neck end and in each fit slice, which would spoil the fit test. Undo: remove the `hull()` in `cut_up()`.
- **The outer edge has a 3 mm radius** (2026-12-31, S1): the plan asks for a rounded edge without a number, and 3 mm rounds nearly all
  of the 5 mm height. Undo: change `edge_r`.
- **`make clean` does not delete `suit_hanger.3mf`** (2026-12-31, S1): it may be a saved slicer project. `make suit_hanger`
  without `OUTDIR` does overwrite it, as in the root before. Undo: add it to the `clean` rule.
- **The block in `clash` runs below the whole arm, not only from 150 mm out** (2026-12-31, S2): a bar across the slot nearer the neck
  would stop the pad from dropping on, and the shorter block did not find it. Undo: start the block at 150 in `obstacles()`.
- **`neck_gap` stays 8** (2026-12-31, S2): on the photo the top of the arm rises more than 0.3 mm above its straight line until 7.7 mm
  from the neck corner on the left arm and 6.4 mm on the right, each about 1.5 mm uncertain. That is too close to decide, so H1
  check 3 tests it. Undo: raise `neck_gap`; the pad gets shorter by the same amount.
- **`arm_run` stays 212 until H1** (2026-12-31, S2): a new measurement of the photo gives about 214 mm on the left arm and 219 mm on the
  right, a few mm uncertain. At 212 the slot ends at 214, too short for the right arm. The fit test does not depend on it. With one
  length for both arms, the pad on the shorter arm ends about 5 mm further past its tip. Undo: set `arm_run` per arm in S3.
  Settled in S3: the user measured 205 mm on both arms.
- **The 2 mm spacing in the 3MF files stays** (2026-12-31, S2): the model keeps 20 mm, but the shared `orca_check.py` arranges the plate again.
  Slices and pads moved 20 mm apart also slice without a warning, for about 1 minute more. Undo: change `orca_check.py`.
  Undone the same day, see the last call.
- **`make renders` has three more views** (2026-12-31, S2): `underside`, `tip` and `fit_slots`, to see the strut and the tip in the slot.
  Undo: take them out of `VIEWS` in the Makefile.
- **Skirts 9 mm deep instead of 14, and no pins** (2026-12-31): the user's choice, to save material. Measured for two pads: 65.5 g
  and 2 h 08 min, against 77.6 g and 2 h 27 min. A slot only at the neck and the strut came to 66.9 g, with a weaker middle. Undo:
  take `shoulder_pad.scad` from commit 944e59a.
- **The 3MF files keep the model's own 20 mm spacing** (2026-12-31): the user asked for it. `orca_check.py` has a new setting for the
  `ORCA:` line, `arrange=0`: it keeps the model's layout and centres it on the bed. Models without it are arranged as before.
  Undo: take `arrange=0` off the `ORCA:` line.
- **Slot 7.4 mm, with a glue channel** (2027-01-01): the user found 7.9 mm about 0.5 mm too wide, and asked if the glue has space. The
  arm measured 7.5-7.7 mm, so the second fit test decides. Undo: `slot_w = 7.9`, `glue_d = 0`.
- **Strut walls** (2027-01-01): the user's request. They hold the strut front and back. They do not stop the pad from sliding along the
  arm: the closed end does that at the tip. Undo: take `strut_walls()` out of `pad()`.
- **Outer corners 14 mm instead of 5** (2027-01-01): the user asked for rounder outer points. Undo: `corner_r = 5`.
- **At most 7 pads on a plate** (2027-01-01): the strut walls make the row a little longer, so that is three hangers.

## Prompt for the build session

> Build the hanger shoulder pads in `/data4/projects/3dprinting`, branch `develop`. Read
> `.github/copilot_instructions.md` (the repo's rules), then `hangers/PLAN.md` in full. Step P is done. You only
> orchestrate: run S1, then S2, each as one subagent with `model: "opus"` and effort high. Give each a
> self-contained brief: its step and plan section, the files it may change, its gates, the git rules, and a short
> report at the end (commit, what changed, gate results, time and grams, calls made, anything unfinished). Check
> each report; a failed gate goes back to a subagent. Do not block on me: make each call, write it in the plan
> with the reason and how to undo it, and go on. Finish with step D, then tell me that `hangers/fit.3mf` is
> ready, its time and grams, and the four H1 checks. S3, the final pad size, waits for my H1 results.
