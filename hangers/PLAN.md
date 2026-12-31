# Plan: wide shoulder pads for the existing plastic hangers

Status: planned 2026-12-31, not built.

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
| Neck to strut | 180 mm | user, measured |
| Total width, tip to tip | 425 mm | user, measured |
| Neck corner to outside of bent tip, along the arm | about 212 mm | **photo estimate, can be 15 mm out** |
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
| `slot_clear` | 0.2 per side | slot width = 7.7 + 2 × 0.2 = 8.1 |
| `skirt_t` | 3.2 | wall beside the slot at its mouth |
| `skirt_bot` | h = -14 | bottom of the skirts, about 4 mm below the arm |
| `arm_run` | 212 | neck corner to outside of tip; **the user's tape reading replaces it** |
| `neck_gap` | 8 | the pad starts this far from the neck corner, to clear the hook's lower bend |
| `tip_slack`, `cap` | 2, 3 | free space past the tip, then the closed end |

- Pad length = `arm_run - neck_gap + tip_slack + cap` = 209 mm. The finished hanger is about 435 mm wide.
- The slot is open at the bottom with a half-round top. The strut and the bent tip pass down between the
  skirts. With the oval arm in a parallel slot, this stops the pad from rolling.
- The underside slopes straight from the outer edge to the skirt.
- The outer end is rounded with a 5 mm radius.
- The bed end has a 0.4 mm chamfer, and the slot mouth a 0.8 mm lead-in.

**Fixing.** The hangers may be polypropylene, which super glue barely sticks to, so the glue is not trusted alone.
- Two 2.1 mm holes run front to back through both skirts, just below the arm: centre at
  `h = -(9.8 + 0.15 + 1.05) = -11`, at 30 and 120 mm from the pad's neck end, both clear of the strut.
- A piece of 1.75 mm filament goes through each hole under the arm and is cut flush. PLA glues well to PLA, so
  the pins lock the pad on even if the glue lets go of the hanger.
- The jacket's weight presses the pad onto the arm. The pins only resist lifting.

**Printing.** PLA, standing on the neck end, about 209 mm tall, no supports.
- The wings then bend within the layers, not across them. Lying flat, the crown or the slot would need supports.
- The slot's closed end is an 8.1 mm bridge between two walls. It is the only flat down-facing area allowed.
- Two repo rules were checked and add no part here. The skirts thicken into the body within 7 mm, so they
  are not thin free walls and need no column. The arm supports the pad along its length and no layer lies along
  the slot walls, so no collar is needed.

```
// ORCA: printer="Qidi Q2 0.4 nozzle @Q2 0.4" process="0.20mm Standard @Qidi Q2"
// ORCA: filament="SUNLU PLA+ 2.0 @Q2 0.4" brim_type=outer_only brim_width=8
// ORCA: wall_loops=2 sparse_infill_density=8% sparse_infill_pattern=gyroid
```

**Estimate:** about 39 g per pad, so about 80 g per hanger, calculated from the cross-section. OrcaSlicer gives the real figures.

**Values of `part`:**
- `plate`: `n_pads` pads (default 2), looped at the top level of the render section, at least 20 mm apart for the brims.
- `fit`: three 25 mm slices with `slot_clear` 0.1, 0.2 and 0.35. Each has one pin hole 5 mm from an end, and
  1, 2 or 3 shallow grooves along the crown to tell them apart. About 13 g.
- `assembly`: both pads in colour on a phantom hanger with the 27° slope.
- `clash`: the pad intersected with the largest phantom arm (7.7 × 9.8), its pins, and a 7.7 mm thick block below the
  arm from 150 mm out to the tip. The block stands for the strut and the bent tip wherever they really are. Must be empty.

**Asserts:** pad height ≤ 250; plate plus brims within 270 × 270; both pins less than 150 mm from the neck corner.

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
| S1 | Move the suit hanger, add the photo, write the model and the Makefile, pass the gates | P | - | main | this machine | high |
| S2 | Check S1 independently from scratch, fix what is wrong, make and look at the renders, write figures and status into the plan | S1 | - | main | this machine | high |
| D | If any call needs the user's word, one decision sheet from `~/.claude/templates/decision-page.html`; otherwise none. Report time and grams | S2 | - | main | this machine | main session |
| H1 | **User:** print `fit.3mf` and do the checks below | D | printer | - | - | the user's hands |
| S3 | Set `arm_run` and `slot_clear` from H1, re-run the gates, commit, export `pads.3mf` | H1 | - | main | this machine | small edit, done with the user |
| H2 | **User:** print `pads.3mf`, then fit and glue | S3 | printer | - | - | the user's hands |

**Gates for S1, S2 and S3:**
1. `plate`, `fit`, `assembly` and `clash` run with no `^ERROR` or `^WARNING`.
2. `clash` is empty. Delete the old output first, then expect `Current top level object is empty`.
3. `make fit` and `make pads` pass `orca_check.py` with no warning. Record time and grams.
4. Export `plate` and `fit` as binary STL to the session scratchpad and run `tools/overhang_scan.py` and
   `tools/floating_scan.py`. Only the slot's end bridge, the tops of the pin holes and the bed chamfer may show.
5. If a pad is over 45 g, stop adding features and report it.
6. S1 and S2 only: `make suit_hanger OUTDIR=<scratchpad>` gives the same result as in the root before the move. If it
   already failed the slicer check there, report that and do not fix it.

**Git:** commit only the paths in the Files table, by name, on `develop`, with messages that start "Hanger pads:" and the
attribution line, then push. All other uncommitted files in the tree are the user's: do not touch them.

**Calls while building:** make them, add them under "Calls made" with the reason and how to undo them, and go on.

## Verification

**H1, with the fit test and the hanger:**
1. Which slice (1, 2 or 3 grooves) drops over the arm by hand with the least wobble?
2. Does a piece of filament pass through its hole under the arm?
3. Does the slice also sit fully down over the strut?
4. Tape reading: neck corner to the outside of the bent tip, along the top of the arm.

**H2, fitting:**
1. Roughen the arm with sandpaper and wipe it with alcohol.
2. Dry-fit the pad, then push both filament pins through to check them. Take it all off again.
3. Put super glue gel in the slot. Gel fills the gap; thin glue runs out.
4. Press the pad on, push the pins in, put a drop of glue on each pin end, and cut the pins flush.
5. After a day, hang the heaviest jacket on it. The pads must not roll, slide or lift.

## Calls made

- **PLA, not ABS** (2026-12-31): the user's choice. The arm carries the load along the whole pad. Undo: change the filament on
  the `ORCA:` line and print the fit test again.
- **Pins as well as glue** (2026-12-31): the plastic is unknown and may not take super glue. Undo: leave the pins out.
- **Pads end about 5 mm past the tip** (2026-12-31): the user's choice, after 425 mm turned out to be the real width. Undo:
  raise `cap`.
- **The phantom arm in `clash` has round ends and parallel sides** (2026-12-31, S1): every oval of 7.7 x 9.8 fits inside that
  shape, so it is the hardest arm to clear. Undo: change `arm()` in `shoulder_pad.scad`.
- **The 0.4 mm bed chamfer also goes round the slot** (2026-12-31, S1): the first layers spread a little, and would narrow the slot at
  the neck end and in each fit slice, which would spoil the fit test. Undo: remove the `hull()` in `cut_up()`.
- **The outer edge has a 3 mm radius** (2026-12-31, S1): the plan asks for a rounded edge without a number, and 3 mm rounds nearly all
  of the 5 mm height. Undo: change `edge_r`.
- **The fit slices' pin hole is 5 mm from the upper end as printed** (2026-12-31, S1): away from the brim and the first layers. Undo:
  set `fit_pin = 20`.
- **`make clean` does not delete `suit_hanger.3mf`** (2026-12-31, S1): it may be a saved slicer project. `make suit_hanger`
  without `OUTDIR` does overwrite it, as in the root before. Undo: add it to the `clean` rule.

## Prompt for the build session

> Build the hanger shoulder pads in `/data4/projects/3dprinting`, branch `develop`. Read
> `.github/copilot_instructions.md` (the repo's rules), then `hangers/PLAN.md` in full. Step P is done. You only
> orchestrate: run S1, then S2, each as one subagent with `model: "opus"` and effort high. Give each a
> self-contained brief: its step and plan section, the files it may change, its gates, the git rules, and a short
> report at the end (commit, what changed, gate results, time and grams, calls made, anything unfinished). Check
> each report; a failed gate goes back to a subagent. Do not block on me: make each call, write it in the plan
> with the reason and how to undo it, and go on. Finish with step D, then tell me that `hangers/fit.3mf` is
> ready, its time and grams, and the four H1 checks. S3, the final pad size, waits for my H1 results.
